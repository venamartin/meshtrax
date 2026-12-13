"""Score filtered audio: bits per frame and seconds per packet, per filter.

    uv run filtcompare.py models.pkl "<tables>"... --sets clean=<dir> ... --filters none hpf ...

Each set dir holds <set>-<filter>.npz files (encode.py output). For each set,
filter and table set: bits per index, bits per frame at 2-4 codebooks and
seconds per 150-byte packet (1,192 bits / bits per frame / 12.5).
"""

import argparse
import json
import pickle
from pathlib import Path

import numpy as np

from models import load_clips
from sparse import bits_sparse

FPS = 12.5


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("models")
    ap.add_argument("tables", nargs="+")
    ap.add_argument("--sets", nargs="+", required=True, help="name=path pattern with {f} for the filter")
    ap.add_argument("--filters", nargs="+", required=True)
    ap.add_argument("--out")
    a = ap.parse_args()
    fitted = pickle.load(open(a.models, "rb"))
    rows = []
    for spec in a.sets:
        name, pattern = spec.split("=", 1)
        for f in a.filters:
            path = Path(pattern.format(f=f))
            if not path.exists():
                continue
            clips, _ = load_clips(path)
            for t in a.tables:
                bpi = [float(np.concatenate(bits_sparse(fitted[t][k], clips, k)).mean()) for k in range(4)]
                row = {"set": name, "filter": f, "tables": t, "bits_per_index": [round(b, 3) for b in bpi]}
                for ncb in (2, 3, 4):
                    row[f"s_per_packet_{ncb}"] = round(1192 / sum(bpi[:ncb]) / FPS, 2)
                rows.append(row)
                print(json.dumps(row), flush=True)
    if a.out:
        json.dump(rows, open(a.out, "w"), indent=1)


if __name__ == "__main__":
    main()
