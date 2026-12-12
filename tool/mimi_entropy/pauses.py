"""Shorten long pauses before encoding (sender side), keeping the speech untouched.

    uv run pauses.py <in dir> <out dir> --cap 0.4 [--ref <dir>]

A pause is a stretch within 6 dB of the noise floor (10th percentile of 20 ms
loudness, smoothed over 100 ms; the rule split.py uses). Quiet at the start and
end (at least 100 ms) is removed entirely. Each pause inside longer than --cap
keeps --cap seconds, half at each end, joined with a 10 ms crossfade.
--ref finds the pauses in another folder's files of the same names (the
unfiltered audio), so a filtered version is cut at exactly the same places.
Writes 24 kHz 16-bit WAVs.
"""

import argparse
from pathlib import Path

import numpy as np
import soundfile as sf

from encode import AUDIO, SR, load

HOP = SR // 50  # 20 ms
FADE = SR // 100  # 10 ms


def pause_spans(x, min_len):
    n = len(x) // HOP
    db = 20 * np.log10(np.sqrt(np.mean(x[: n * HOP].reshape(n, HOP) ** 2, axis=1)) + 1e-9)
    db = np.convolve(np.pad(db, 2, mode="edge"), np.ones(5) / 5, "valid")
    quiet = np.append(db < np.percentile(db, 10) + 6, False)
    spans, start = [], None
    for i, q in enumerate(quiet):
        if q and start is None:
            start = i
        elif not q and start is not None:
            if (i - start) * HOP > min_len * SR:
                spans.append((start * HOP, i * HOP))
            start = None
    return spans


def shorten(x, spans, cap):
    """spans: quiet stretches of at least 100 ms. Edge ones go; inner ones over cap shrink."""
    if spans and spans[0][0] == 0:
        x = x[spans[0][1]:]
        spans = [(s - spans[0][1], e - spans[0][1]) for s, e in spans[1:]]
    if spans and spans[-1][1] >= len(x) - HOP:
        x = x[: spans[-1][0]]
        spans = spans[:-1]
    keep = int(cap * SR) // 2
    spans = [(s, e) for s, e in spans if e - s > cap * SR]
    out, pos = [], 0
    for s, e in spans:
        out.append(x[pos : s + keep])
        tail = x[e - keep : e]
        if out[-1].size >= FADE and tail.size >= FADE:  # crossfade the join
            ramp = np.linspace(0, 1, FADE, dtype=np.float32)
            head = out[-1]
            out[-1] = np.concatenate([head[:-FADE], head[-FADE:] * (1 - ramp) + tail[:FADE] * ramp])
            tail = tail[FADE:]
        out.append(tail)
        pos = e
    out.append(x[pos:])
    return np.concatenate(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("in_dir", type=Path)
    ap.add_argument("out_dir", type=Path)
    ap.add_argument("--cap", type=float, required=True)
    ap.add_argument("--ref", type=Path)
    a = ap.parse_args()
    before = after = 0
    for p in sorted(q for q in a.in_dir.rglob("*") if q.suffix.lower() in AUDIO):
        x = load(p)
        ref = x
        if a.ref:
            r = next(a.ref.glob(p.relative_to(a.in_dir).with_suffix("").as_posix() + ".*"))
            ref = load(r)[: len(x)]
        y = shorten(x, pause_spans(ref, 0.1), a.cap)
        out = (a.out_dir / p.relative_to(a.in_dir)).with_suffix(".wav")
        out.parent.mkdir(parents=True, exist_ok=True)
        sf.write(out, np.clip(y, -1, 1), SR, subtype="PCM_16")
        before += len(x)
        after += len(y)
    print(f"cap {a.cap} s: {before / SR:.1f} s -> {after / SR:.1f} s ({1 - after / before:.0%} shorter) -> {a.out_dir}")


if __name__ == "__main__":
    main()
