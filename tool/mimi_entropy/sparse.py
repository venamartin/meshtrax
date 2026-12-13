"""Sparse context model with escape (PPM style), all integers.

For codebook k, the context is one full 2,048-value index: the same codebook's
previous index ("prev") or codebook k-1's index in this frame ("lower"). Each
context keeps a short list of the symbols seen after it in training (count >=
min_count) plus an escape count. A symbol is coded from [list counts..., escape];
a symbol not in the list costs the escape and is then coded by the parent model
(a CodebookModel from models.py). Where the context is unknown (prev at a packet
start) the parent codes it directly.

App size: 3 bytes per entry (11-bit symbol + 13-bit count), plus 2,048 x
(offset 3 bytes + escape 2 bytes) per codebook, plus the parent's tables.
"""

from dataclasses import dataclass

import numpy as np

from models import N, TOTAL, CodebookModel

COUNT_MAX = (1 << 13) - 1


@dataclass
class SparseModel:
    source: str  # "prev" or "lower"
    parent: CodebookModel
    offsets: np.ndarray  # (N + 1,) entries of context x are [offsets[x], offsets[x+1])
    syms: np.ndarray  # sorted within each context
    counts: np.ndarray
    escape: np.ndarray  # (N,)
    gamma: float = 0.0
    min_count: int = 1

    def size_bytes(self):
        return len(self.syms) * 3 + N * 5 + self.parent.size_bytes()

    # --- coding steps, shared by the estimate and the real coder -------------

    def steps(self, s, prev, lower, start):
        """[(cum, freq, total), ...] the coder emits for symbol s."""
        x = None if (self.source == "prev" and start) else (prev if self.source == "prev" else lower)
        if x is None:
            return self._parent_steps(s, prev, lower, start)
        a, b = self.offsets[x], self.offsets[x + 1]
        cs = self.counts[a:b]
        total = int(cs.sum() + self.escape[x])
        i = np.searchsorted(self.syms[a:b], s)
        if i < b - a and self.syms[a + i] == s:
            return [(int(cs[:i].sum()), int(cs[i]), total)]
        return [(int(cs.sum()), int(self.escape[x]), total)] + self._parent_steps(s, prev, lower, start)

    def decode(self, dec, prev, lower, start):
        x = None if (self.source == "prev" and start) else (prev if self.source == "prev" else lower)
        if x is None:
            return self.parent.decode(dec, prev, lower, start)
        a, b = self.offsets[x], self.offsets[x + 1]
        cum = np.concatenate([[0], np.cumsum(self.counts[a:b])])
        t = dec.target(int(cum[-1] + self.escape[x]))
        if t < cum[-1]:
            i = int(np.searchsorted(cum, t, side="right") - 1)
            dec.consume(int(cum[i]), int(self.counts[a + i]))
            return int(self.syms[a + i])
        dec.consume(int(cum[-1]), int(self.escape[x]))
        return self.parent.decode(dec, prev, lower, start)

    def _parent_steps(self, s, prev, lower, start):
        return self.parent.steps(s, prev, lower, start)


def build_sparse(train, k, source, parent, min_count, gamma):
    own = np.concatenate([c[k][1:] if source == "prev" else c[k] for c, _ in train])
    ctx = np.concatenate([c[k][:-1] if source == "prev" else c[k - 1] for c, _ in train])
    keys, n = np.unique(ctx * N + own, return_counts=True)
    d_all = np.bincount(keys // N, minlength=N)  # distinct followers before pruning
    keep = n >= min_count
    pruned = np.bincount(keys[~keep] // N, weights=n[~keep], minlength=N)
    keys, n = keys[keep], n[keep]
    x = keys // N
    offsets = np.concatenate([[0], np.cumsum(np.bincount(x, minlength=N))])
    escape = np.maximum(1, np.round(gamma * d_all + pruned)).astype(np.int64)
    # a busy context's counts are halved until its total fits the coder (2^16)
    shift = np.full(N, -1)
    for s in range(16):
        tot = np.bincount(x, weights=np.maximum(1, n >> s), minlength=N) + np.maximum(1, escape >> s)
        shift[(shift < 0) & (tot <= TOTAL * 2)] = s
    n = np.minimum(np.maximum(1, n >> shift[x]), COUNT_MAX)
    escape = np.maximum(1, escape >> shift)
    assert (np.bincount(x, weights=n, minlength=N) + escape).max() <= TOTAL * 2
    return SparseModel(source, parent, offsets, (keys % N).astype(np.int64), n.astype(np.int64), escape, gamma, min_count)


def bits_sparse(m, clips, k, packet_starts=None):
    """Vectorised code length per frame, same result as summing log2(total/freq) over steps()."""
    p = m.parent
    out = []
    keys = m.syms + np.repeat(np.arange(N), np.diff(m.offsets)) * N
    cnt_by_ctx = np.bincount(np.repeat(np.arange(N), np.diff(m.offsets)), weights=m.counts, minlength=N)
    tot = cnt_by_ctx + m.escape
    for i, (c, _) in enumerate(clips):
        T = c.shape[1]
        start = packet_starts[i] if packet_starts is not None else (np.arange(T) == 0)
        lower = c[k - 1] if k > 0 else c[k]
        prow = p.contexts(c[k], lower, start)
        parent_bits = np.log2(TOTAL) - np.log2(p.tables[prow, c[k]])
        if m.source == "prev":
            x = np.concatenate([[0], c[k][:-1]])
            usable = ~start
        else:
            x = lower
            usable = np.ones(T, bool)
        key = x * N + c[k]
        j = np.searchsorted(keys, key)
        hit = (j < len(keys)) & (keys[np.minimum(j, len(keys) - 1)] == key)
        f = np.where(hit, m.counts[np.minimum(j, len(keys) - 1)], m.escape[x])
        b = np.log2(tot[x]) - np.log2(f) + np.where(hit, 0, parent_bits)
        out.append(np.where(usable, b, parent_bits))
    return out


def fit_sparse(train, k, source, parent, min_count, gammas=(0.1, 0.25, 0.5, 1, 2)):
    """Pick gamma on a held-out 10% of the training clips, then build on all."""
    cut = int(len(train) * 0.9)
    fit_set, val = train[:cut], train[cut:]
    g = min(gammas, key=lambda g: np.concatenate(
        bits_sparse(build_sparse(fit_set, k, source, parent, min_count, g), val, k)).mean())
    return build_sparse(train, k, source, parent, min_count, g)
