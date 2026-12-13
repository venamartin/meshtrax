"""Cross-entropy estimates for each coding method (plan steps 2-6, 8).

    uv run measure.py <train.npz> <test.npz> [<test2.npz> ...] --out results.json

For each test set and 2 / 4 codebooks: bits per index per codebook, bps, and
seconds of speech per 150-byte packet (greedy packing, the coder restarted at
each packet). Packet stats use only packets that were filled, not each clip's
last one. Also the silence-trimming saving.
"""

import argparse
import json
import pickle
from pathlib import Path

import numpy as np

from models import N, CodebookModel, Spec, bits, fit, load_clips
from sparse import bits_sparse, fit_sparse

FPS = 12.5
PACKET_BITS = 150 * 8 - 8  # one byte per packet holds its frame count

METHODS = {
    # name: (spec for codebook 1, spec for codebooks 2+)
    "Order-0": (Spec(), Spec()),
    "Prev, hash 64": (Spec(prev_b=64, bucketing="hash"), Spec(prev_b=64, bucketing="hash")),
    "Prev, cluster 16": (Spec(prev_b=16), Spec(prev_b=16)),
    "Prev, cluster 64": (Spec(prev_b=64), Spec(prev_b=64)),
    "Prev, cluster 256": (Spec(prev_b=256), Spec(prev_b=256)),
    "Lower, cluster 64": (Spec(prev_b=64), Spec(lower_b=64)),
    "Prev 16 x lower 16": (Spec(prev_b=64), Spec(prev_b=16, lower_b=16)),
    "Prev full 2048 (reference)": (Spec(prev_b=2048), Spec(prev_b=2048)),
}

SPARSE = {
    # name: [(source, parent method, min count)] for codebook 1, then for codebooks 2+
    "Sparse, order-0 parents": [("prev", "Order-0", 1), ("lower", "Order-0", 1)],
    "Sparse, min count 1": [("prev", "Order-0", 1), ("lower", "Prev, cluster 16", 1)],
    "Sparse, min count 2": [("prev", "Prev, cluster 16", 2), ("lower", "Prev, cluster 16", 2)],
    "Sparse, min count 3": [("prev", "Order-0", 3), ("lower", "Order-0", 3)],
}


def any_bits(m, clips, k, starts=None):
    return (bits if isinstance(m, CodebookModel) else bits_sparse)(m, clips, k, starts)


def speech_span(rms_db):
    """Simple energy VAD: frames above max(peak - 35 dB, -55 dBFS), one frame of margin."""
    thr = max(rms_db.max() - 35, -55)
    on = np.where(rms_db > thr)[0]
    if len(on) == 0:
        return 0, 0
    return max(on[0] - 1, 0), min(on[-1] + 2, len(rms_db))


def pack(cost_ctx, cost_start, capacity=PACKET_BITS):
    """Greedy packing of one clip. Returns [(frames, bits, full)]."""
    packets, t, T = [], 0, len(cost_ctx)
    while t < T:
        used, n = cost_start[t], 1
        t += 1
        while t < T and used + cost_ctx[t] <= capacity:
            used += cost_ctx[t]
            n += 1
            t += 1
        packets.append((n, used, t < T))
    return packets


def adaptive_bits(clips, k, inc=32, limit=1 << 16):
    """Adaptive order-0, flat start in every clip."""
    out = []
    for c, _ in clips:
        f = np.ones(N, dtype=np.int64)
        tot = N
        b = np.empty(c.shape[1])
        for t, s in enumerate(c[k]):
            b[t] = np.log2(tot) - np.log2(f[s])
            f[s] += inc
            tot += inc
            if tot > limit:
                f = (f + 1) // 2
                tot = f.sum()
        out.append(b)
    return out


def summarize(per_cb, clips, ncb, start_cost=None):
    """per_cb: list over codebooks of list over clips of per-frame bits (context
    model); start_cost: same at packet start (prev unknown)."""
    start_cost = start_cost or per_cb
    bpi = [float(np.concatenate(x).mean()) for x in per_cb[:ncb]]
    secs, fills = [], []
    for i in range(len(clips)):
        ctx = sum(per_cb[k][i] for k in range(ncb))
        st = sum(start_cost[k][i] for k in range(ncb))
        for n, used, full in pack(ctx, st):
            if full:
                secs.append(n / FPS)
    secs = np.array(secs)
    return {
        "bits_per_index": bpi,
        "bps": sum(bpi) * FPS,
        "sec_per_packet_mean": float(secs.mean()) if len(secs) else None,
        "sec_per_packet_p5": float(np.percentile(secs, 5)) if len(secs) else None,
        "full_packets": int(len(secs)),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("train")
    ap.add_argument("tests", nargs="+")
    ap.add_argument("--out", default="results.json")
    ap.add_argument("--models", default="models.pkl", help="save fitted models here")
    a = ap.parse_args()

    train, _ = load_clips(a.train)
    tests = {Path(t).stem: load_clips(t)[0] for t in a.tests}
    print(f"train: {len(train)} clips, {sum(c.shape[1] for c, _ in train) / FPS / 60:.1f} min")

    results, fitted = {}, {}
    def fitted_models():
        for name, (s1, s2) in METHODS.items():
            yield name, [fit(train, k, s1 if k == 0 else s2) for k in range(4)]
        for name, (c1, c2) in SPARSE.items():
            yield name, [fit_sparse(train, k, src, fitted[par][k], mc)
                         for k, (src, par, mc) in enumerate([c1, c2, c2, c2])]

    for name, models in fitted_models():
        fitted[name] = models
        size = {n: sum(m.size_bytes() for m in models[:n]) for n in (2, 4)}
        results[name] = {"table_bytes": size,
                         "beta": [getattr(m, "beta", None) or getattr(m, "gamma", None) for m in models]}
        for tname, clips in tests.items():
            per = [any_bits(models[k], clips, k) for k in range(4)]
            starts = [np.ones(c.shape[1], bool) for c, _ in clips]
            st = [any_bits(models[k], clips, k, starts) for k in range(4)]
            for ncb in (2, 4):
                results[name][f"{tname}/{ncb}"] = summarize(per, clips, ncb, st)
        print(name, {k: v for k, v in results[name].items() if "/2" in k or k == "table_bytes"}, flush=True)

    results["Fixed 11 bits"] = {"table_bytes": {2: 0, 4: 0}}
    results["Adaptive order-0, flat start"] = {"table_bytes": {2: 0, 4: 0}}
    for tname, clips in tests.items():
        fixed = [[np.full(c.shape[1], 11.0) for c, _ in clips]] * 4
        adapt = [adaptive_bits(clips, k) for k in range(4)]
        for ncb in (2, 4):
            results["Fixed 11 bits"][f"{tname}/{ncb}"] = summarize(fixed, clips, ncb)
            # adaptive: restarting per packet would make it worse still; measured per clip
            results["Adaptive order-0, flat start"][f"{tname}/{ncb}"] = summarize(adapt, clips, ncb)

    # silence: how many frames an energy VAD trims from each clip's ends
    sil = {}
    for tname, clips in tests.items():
        total = sum(c.shape[1] for c, _ in clips)
        kept = sum(b - a for a, b in (speech_span(r) for _, r in clips))
        sil[tname] = {"frames": total, "trimmed_frames": total - kept, "saving": 1 - kept / total,
                      "mean_clip_s": total / len(clips) / FPS}
    results["_silence"] = sil

    Path(a.out).write_text(json.dumps(results, indent=1, default=float))
    with open(a.models, "wb") as f:
        pickle.dump(fitted, f)
    print("silence", sil)


if __name__ == "__main__":
    main()
