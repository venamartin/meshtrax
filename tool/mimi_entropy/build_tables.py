"""Build the recommended sparse tables (all 4 codebooks) from one or more token files.

    uv run build_tables.py <out.pkl> <name> <train.npz>... [--min-count 1]

Adds them to <out.pkl> under <name> (a file of {name: [4 models]}, as
measure.py writes), for realcode.py and golden.py. The final tables:

    uv run build_tables.py $D/models200.pkl "Sparse 200 h, min 1" \\
        $D/train100-clean.npz $D/train100-noisy.npz
"""

import argparse
import pickle
from pathlib import Path

from models import Spec, fit, load_clips
from sparse import fit_sparse

SOURCES = ("prev", "lower", "lower", "lower")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out", type=Path)
    ap.add_argument("name")
    ap.add_argument("train", nargs="+")
    ap.add_argument("--min-count", type=int, default=1)
    a = ap.parse_args()
    train = sum((load_clips(f)[0] for f in a.train), [])
    models = [fit_sparse(train, k, SOURCES[k], fit(train, k, Spec()), a.min_count) for k in range(4)]
    saved = pickle.load(open(a.out, "rb")) if a.out.exists() else {}
    saved[a.name] = models
    pickle.dump(saved, open(a.out, "wb"))
    print(a.name, "sizes KB", [round(m.size_bytes() / 1024) for m in models])


if __name__ == "__main__":
    main()
