"""Static probability models for Mimi token streams, as integer frequency tables.

Every model gives, for codebook k at frame t, a context id and a table of 2,048
integer frequencies that sum to TOTAL. The range coder and the cross-entropy
estimates both use these quantized tables, so estimates match what a coder can do.

Context sources:
  prev   the same codebook's index in the previous frame (none at a clip or
         packet start: the model falls back to its parent table)
  lower  codebook k-1's index in the same frame (codebook 2 and up)

A source's 2,048 values are grouped into B buckets, either by `index % B`
("hash") or by distributional clustering on the table-building set ("cluster",
which costs a 2,048-byte map per source in the app).
"""

from dataclasses import dataclass, field

import numpy as np

N = 2048
TOTAL = 1 << 15  # every table sums to this; leaves range // TOTAL >= 512 in the coder


def load_clips(path):
    z = np.load(path)
    codes, starts, rms = z["codes"].astype(np.int64), z["starts"], z["rms_db"]
    return [
        (codes[:, a:b], rms[a:b]) for a, b in zip(starts[:-1], starts[1:])
    ], list(z["names"])


def quantize(p):
    """Probabilities (..., N) -> integer freqs >= 1 summing exactly to TOTAL."""
    p = np.asarray(p, dtype=np.float64)
    f = 1 + np.floor(p * (TOTAL - N)).astype(np.int64)
    short = TOTAL - f.sum(axis=-1)
    idx = np.argmax(p, axis=-1)
    np.add.at(f.reshape(-1, N), (np.arange(f.size // N), idx.reshape(-1)), short.reshape(-1))
    return f


def counts2d(xs, ys, nx):
    m = np.zeros((nx, N), dtype=np.float64)
    np.add.at(m, (xs, ys), 1)
    return m


def cluster(pair_counts, B, iters=30, seeds=3):
    """Group the rows (context values) of a (N, N) count matrix into B buckets,
    maximising the training log-likelihood of the column symbol. Returns (N,) map."""
    if B >= N:
        return np.arange(N)
    row_n = pair_counts.sum(axis=1)
    p0 = (pair_counts.sum(axis=0) + 0.5) / (pair_counts.sum() + 0.5 * N)
    best, best_ll = None, -np.inf
    for seed in range(seeds):
        rng = np.random.default_rng(seed)
        # start: busiest rows as centres
        order = np.argsort(-row_n)
        a = np.full(N, -1)
        a[order[:B]] = np.arange(B)
        a[a < 0] = rng.integers(0, B, size=(a < 0).sum())
        for _ in range(iters):
            q = np.zeros((B, N))
            np.add.at(q, a, pair_counts)
            q = (q + 2.0 * p0) / (q.sum(axis=1, keepdims=True) + 2.0)
            ll = pair_counts @ np.log(q).T  # (N, B)
            new = np.argmax(ll, axis=1)
            new[row_n == 0] = a[row_n == 0]
            if (new == a).all():
                break
            a = new
            # refill empty buckets with the worst-fit rows
            used = np.bincount(a, minlength=B)
            for e in np.where(used == 0)[0]:
                fit = ll[np.arange(N), a] / np.maximum(row_n, 1)
                fit[row_n == 0] = np.inf
                a[np.argmin(fit)] = e
        total_ll = ll[np.arange(N), a].sum()
        if total_ll > best_ll:
            best, best_ll = a.copy(), total_ll
    return best


@dataclass
class Spec:
    """One codebook's context recipe. prev_b / lower_b: buckets (0 = not used)."""

    prev_b: int = 0
    lower_b: int = 0
    bucketing: str = "cluster"  # or "hash"


@dataclass
class CodebookModel:
    spec: Spec
    tables: np.ndarray  # (contexts, N) int freqs
    prev_map: np.ndarray | None
    lower_map: np.ndarray | None
    fallback: int  # row used when prev is unknown, for each lower bucket: fallback + lower bucket
    beta: float = 0.0
    nl: int = 1
    extra: dict = field(default_factory=dict)

    def contexts(self, own, lower, start_mask):
        """Context row per frame. own/lower: (T,) indices; start_mask: True where
        prev is unknown (clip or packet start)."""
        T = len(own)
        lb = self.lower_map[lower] if self.lower_map is not None else np.zeros(T, dtype=np.int64)
        if self.prev_map is None:
            return lb
        prev = np.concatenate([[0], own[:-1]])
        pb = self.prev_map[prev]
        ctx = pb * self.nl + lb
        return np.where(start_mask, self.fallback + lb, ctx)

    def row(self, prev, lower, start):
        """Table row for one frame (scalar form of contexts())."""
        lb = int(self.lower_map[lower]) if self.lower_map is not None else 0
        if self.prev_map is None:
            return lb
        if start:
            return self.fallback + lb
        return int(self.prev_map[prev]) * self.nl + lb

    def cum(self):
        if "cum" not in self.extra:
            self.extra["cum"] = np.concatenate(
                [np.zeros((len(self.tables), 1), np.int64), np.cumsum(self.tables, axis=1)], axis=1)
        return self.extra["cum"]

    def steps(self, s, prev, lower, start):
        r = self.row(prev, lower, start)
        return [(int(self.cum()[r, s]), int(self.tables[r, s]), TOTAL)]

    def decode(self, dec, prev, lower, start):
        r = self.row(prev, lower, start)
        cum = self.cum()[r]
        s = int(np.searchsorted(cum, dec.target(TOTAL), side="right") - 1)
        dec.consume(int(cum[s]), int(self.tables[r, s]))
        return s

    def size_bytes(self):
        maps = sum(2048 for m in (self.prev_map, self.lower_map) if m is not None and self.spec.bucketing == "cluster")
        return self.tables.size * 2 + maps


def bucket_map(spec_b, bucketing, pair_counts):
    if bucketing == "hash":
        return np.arange(N) % spec_b
    return cluster(pair_counts, spec_b)


def build(train, k, spec, beta):
    """Fit codebook k's model on training clips with blending weight beta."""
    own = np.concatenate([c[k] for c, _ in train])
    starts = np.concatenate([np.arange(c.shape[1]) == 0 for c, _ in train])
    prev = np.concatenate([np.concatenate([[0], c[k][:-1]]) for c, _ in train])
    lower = np.concatenate([c[k - 1] for c, _ in train]) if k > 0 else None

    c0 = np.bincount(own, minlength=N).astype(np.float64)
    p0 = (c0 + 0.5) / (c0.sum() + 0.5 * N)

    lower_map = None
    nl = 1
    if spec.lower_b and k > 0:
        lower_map = bucket_map(spec.lower_b, spec.bucketing, counts2d(lower, own, N))
        nl = spec.lower_b
    lb = lower_map[lower] if lower_map is not None else np.zeros(len(own), dtype=np.int64)
    # parent tables: lower-only (or order-0), blended toward order-0
    cl = counts2d(lb, own, nl)
    p_lower = (cl + beta * p0) / (cl.sum(axis=1, keepdims=True) + beta) if lower_map is not None else np.tile(p0, (1, 1))

    if not spec.prev_b:
        return CodebookModel(spec, quantize(p_lower), None, lower_map, 0, beta, nl)

    keep = ~starts
    prev_map = bucket_map(spec.prev_b, spec.bucketing, counts2d(prev[keep], own[keep], N))
    ctx = prev_map[prev[keep]] * nl + lb[keep]
    cc = counts2d(ctx, own[keep], spec.prev_b * nl)
    parent = np.repeat(p_lower, spec.prev_b, axis=0) if nl == 1 else np.tile(p_lower, (spec.prev_b, 1))
    p_ctx = (cc + beta * parent) / (cc.sum(axis=1, keepdims=True) + beta)
    tables = np.concatenate([quantize(p_ctx), quantize(p_lower)])
    return CodebookModel(spec, tables, prev_map, lower_map, spec.prev_b * nl, beta, nl)


def bits(model, clips, k, packet_starts=None):
    """Per-frame code length (bits) of codebook k for each clip.
    packet_starts: optional list of boolean arrays marking frames where prev is unknown."""
    out = []
    for i, (c, _) in enumerate(clips):
        start = packet_starts[i] if packet_starts is not None else (np.arange(c.shape[1]) == 0)
        lower = c[k - 1] if k > 0 else c[k]
        ctx = model.contexts(c[k], lower, start)
        f = model.tables[ctx, c[k]]
        out.append(np.log2(TOTAL) - np.log2(f))
    return out


def fit(train, k, spec, betas=(2, 8, 32, 128, 512, 2048, 8192)):
    """Pick beta on a held-out 10% of training clips (by order: different
    speakers in LibriSpeech's sorted layout), then refit on all."""
    cut = int(len(train) * 0.9)
    fit_set, val = train[:cut], train[cut:]
    best = min(betas, key=lambda b: np.concatenate(bits(build(fit_set, k, spec, b), val, k)).mean())
    return build(train, k, spec, best)
