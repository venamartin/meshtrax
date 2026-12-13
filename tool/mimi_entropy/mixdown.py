"""Write a test subset to WAV files, optionally with noise mixed in, for filters to run on.

    uv run mixdown.py <audio dir> <out dir> [--every 5] [--noise DIR... --snr 0 20]

Takes every Nth file (sorted), mixes noise exactly as encode.py does (same
seed per file name), writes 24 kHz 16-bit WAVs with the same relative paths.
"""

import argparse
from pathlib import Path

import soundfile as sf

from encode import AUDIO, SR, load, mix_noise


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("audio_dir", type=Path)
    ap.add_argument("out", type=Path)
    ap.add_argument("--every", type=int, default=5)
    ap.add_argument("--noise", type=Path, nargs="+", default=[])
    ap.add_argument("--snr", type=float, nargs=2, default=(0, 20))
    a = ap.parse_args()
    noises = [load(d / "ch01.wav") for d in a.noise]
    files = sorted(p for p in a.audio_dir.rglob("*") if p.suffix.lower() in AUDIO)[:: a.every]
    total = 0.0
    for p in files:
        rel = p.relative_to(a.audio_dir)
        x = load(p)
        if noises:
            x = mix_noise(x, str(rel), noises, *a.snr)
        out = (a.out / rel).with_suffix(".wav")
        out.parent.mkdir(parents=True, exist_ok=True)
        sf.write(out, x, SR, subtype="PCM_16")
        total += len(x) / SR
    print(f"{len(files)} files, {total / 60:.1f} min -> {a.out}")


if __name__ == "__main__":
    main()
