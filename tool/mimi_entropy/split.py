"""Cut one long recording into voice-note-sized chunks at its pauses.

    uv run split.py <recording> <out dir> [--pause 1.0] [--margin 6] [--min 4] [--max 30]

A pause is a stretch of at least --pause seconds within --margin dB (default 6)
of the noise floor (the 10th percentile of 20 ms loudness, smoothed over
100 ms). Measured from the floor, not the peak, so outdoor noise doesn't hide
the pauses. Cuts go in
the middle of each pause. A chunk shorter than --min seconds joins the next; one
longer than --max is reported and kept whole. Writes 24 kHz WAVs,
<name>_01.wav and on. Keep the out dir in ~/code/meshtrax/private/.
"""

import argparse
from pathlib import Path

import numpy as np
import soundfile as sf

from encode import SR, load

HOP = SR // 50  # 20 ms


def pauses(x, min_pause, margin):
    n = len(x) // HOP
    db = 20 * np.log10(np.sqrt(np.mean(x[: n * HOP].reshape(n, HOP) ** 2, axis=1)) + 1e-9)
    db = np.convolve(np.pad(db, 2, mode="edge"), np.ones(5) / 5, "valid")
    quiet = db < np.percentile(db, 10) + margin
    out, start = [], None
    for i, q in enumerate(np.append(quiet, False)):
        if q and start is None:
            start = i
        elif not q and start is not None:
            if (i - start) * HOP >= min_pause * SR:
                out.append((start * HOP, i * HOP))
            start = None
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("recording", type=Path)
    ap.add_argument("out", type=Path)
    ap.add_argument("--pause", type=float, default=1.0)
    ap.add_argument("--margin", type=float, default=6.0)
    ap.add_argument("--min", type=float, default=4.0)
    ap.add_argument("--max", type=float, default=30.0)
    a = ap.parse_args()
    x = load(a.recording)
    ps = pauses(x, a.pause, a.margin)
    cuts = [0] + [(s + e) // 2 for s, e in ps] + [len(x)]
    # join short pieces onto the next
    merged = [cuts[0]]
    for c in cuts[1:-1]:
        if c - merged[-1] >= a.min * SR:
            merged.append(c)
    if len(x) - merged[-1] < a.min * SR and len(merged) > 1:
        merged.pop()
    merged.append(len(x))
    a.out.mkdir(parents=True, exist_ok=True)
    for i, (s, e) in enumerate(zip(merged[:-1], merged[1:]), 1):
        if (e - s) > a.max * SR:
            print(f"chunk {i} is {(e - s) / SR:.1f} s (over --max; kept whole)")
        sf.write(a.out / f"{a.recording.stem}_{i:02d}.wav", x[s:e], SR)
        print(f"{i:02d}  {s / SR:6.1f} - {e / SR:6.1f} s  ({(e - s) / SR:4.1f} s)")
    print(f"{len(ps)} pauses >= {a.pause} s, {len(merged) - 1} chunks -> {a.out}")


if __name__ == "__main__":
    main()
