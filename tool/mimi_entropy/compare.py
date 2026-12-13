"""Compare tables built from different training sets, on several test sets.

    uv run compare.py --train clean=a.npz noisy=b.npz both=a.npz,b.npz \
                      --test clean=t.npz noisy=u.npz phone=v.npz --out compare.json

Method: "Sparse, order-0 parents" (the recommendation) at several min counts.
For each (training set, min count, test set, codebooks): bits per frame,
bytes per second of speech, seconds per 150-byte packet, and table size.
"""

import argparse
import json

import numpy as np

from measure import PACKET_BITS, pack
from models import Spec, fit, load_clips
from sparse import bits_sparse, fit_sparse

FPS = 12.5
SOURCES = ("prev", "lower", "lower", "lower")


def named(pairs):
    out = {}
    for p in pairs:
        name, paths = p.split("=", 1)
        out[name] = sum((load_clips(f)[0] for f in paths.split(",")), [])
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--train", nargs="+", required=True)
    ap.add_argument("--test", nargs="+", required=True)
    ap.add_argument("--min-counts", type=int, nargs="+", default=[1, 2, 3, 5])
    ap.add_argument("--out", default="compare.json")
    a = ap.parse_args()
    tests = named(a.test)
    results = []
    for tname, tpaths in (p.split("=", 1) for p in a.train):
        train = named([f"{tname}={tpaths}"])[tname]
        hours = sum(c.shape[1] for c, _ in train) / FPS / 3600
        parents = [fit(train, k, Spec()) for k in range(4)]
        for mc in a.min_counts:
            models = [fit_sparse(train, k, SOURCES[k], parents[k], mc) for k in range(4)]
            for sname, clips in tests.items():
                per = [bits_sparse(models[k], clips, k) for k in range(4)]
                st = [bits_sparse(models[k], clips, k, [np.ones(c.shape[1], bool) for c, _ in clips]) for k in range(4)]
                for ncb in (2, 3, 4):
                    bpf = sum(float(np.concatenate(per[k]).mean()) for k in range(ncb))
                    secs = [n / FPS for i in range(len(clips))
                            for n, _, full in pack(sum(per[k][i] for k in range(ncb)), sum(st[k][i] for k in range(ncb)))
                            if full]
                    r = {
                        "train": tname, "train_hours": round(hours, 1), "min_count": mc, "test": sname, "codebooks": ncb,
                        "bits_per_index": [round(float(np.concatenate(per[k]).mean()), 3) for k in range(ncb)],
                        "bits_per_frame": round(bpf, 3),
                        "bytes_per_second": round(bpf * FPS / 8, 2),
                        "sec_per_packet_rate": round(PACKET_BITS / bpf / FPS, 2),
                        "sec_per_packet": round(float(np.mean(secs)), 2) if len(secs) > 20 else None,
                        "sec_per_packet_p5": round(float(np.percentile(secs, 5)), 2) if len(secs) > 20 else None,
                        "table_bytes": sum(m.size_bytes() for m in models[:ncb]),
                    }
                    results.append(r)
                    print(json.dumps(r), flush=True)
    json.dump(results, open(a.out, "w"), indent=1)


if __name__ == "__main__":
    main()
