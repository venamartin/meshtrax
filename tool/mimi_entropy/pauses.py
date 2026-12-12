"""The sender's chain before Mimi: RNNoise, then pause trimming by RNNoise's VAD.

    uv run pauses.py <in dir> <out dir> [--cap 0.4] [--no-denoise]

RNNoise gives, for every 10 ms, the denoised audio and a speech probability.
Speech is where that probability is at least 0.5, widened by 100 ms each side
so word onsets and endings are kept. Everything else is pause: at the start and
end it is removed entirely; inside, a pause longer than --cap keeps --cap
seconds (half at each end, joined with a 10 ms crossfade). --no-denoise trims
the original audio instead (the filter setting switched off; RNNoise still
finds the pauses). Writes 24 kHz 16-bit WAVs.
"""

import argparse
from pathlib import Path

import numpy as np
import soundfile as sf

from encode import AUDIO, SR, load

FADE = SR // 100  # 10 ms
DELAY = SR // 50  # RNNoise's output lags its input by 20 ms
THRESHOLD = 0.5
PAD = 0.1  # seconds of speech kept around what the VAD calls speech


def rnnoise_vad(x):
    """Denoised audio (same length as x) and (speech probability, end sample) per 10 ms frame."""
    from pyrnnoise import RNNoise

    pcm = np.clip(x * 32767, -32768, 32767).astype(np.int16)
    frames = list(RNNoise(SR).denoise_chunk(pcm, partial=True))
    probs = np.array([float(np.asarray(p).reshape(-1)[0]) for p, _ in frames])
    ends = np.cumsum([np.asarray(f).shape[-1] for _, f in frames])
    y = np.concatenate([np.asarray(f).reshape(-1) for _, f in frames]).astype(np.float32) / 32767
    y = np.pad(y, (0, max(0, len(x) - len(y))))[: len(x)]
    return y, probs, ends


def vad_spans(probs, ends):
    """Pause stretches, in samples of the denoised audio."""
    speech = probs >= THRESHOLD
    pad = int(PAD * 100)
    if speech.any():
        speech = np.convolve(speech.astype(int), np.ones(2 * pad + 1, int), "same") > 0
    starts = np.concatenate([[0], ends[:-1]])
    spans, start = [], None
    for i, s in enumerate(np.append(speech, True)):
        if not s and start is None:
            start = i
        elif s and start is not None:
            spans.append((int(starts[start]), int(ends[i - 1])))
            start = None
    return spans


def shorten(x, spans, cap):
    """Pauses at the ends go; inner ones longer than cap keep cap seconds."""
    if spans and spans[0][0] == 0:
        x = x[spans[0][1]:]
        spans = [(s - spans[0][1], e - spans[0][1]) for s, e in spans[1:]]
    if spans and spans[-1][1] >= len(x) - FADE:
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
    return np.concatenate(out).astype(np.float32)


def sender_chain(x, denoise=True, cap=0.4):
    """What the app does before Mimi. cap=None: denoise only, no trimming."""
    y, probs, ends = rnnoise_vad(x)
    if cap is None:
        return y if denoise else x
    spans = vad_spans(probs, ends)
    if denoise:
        return shorten(y, spans, cap)
    n = len(x)
    spans = [(max(0, s - DELAY), e if e >= n - FADE else max(0, e - DELAY)) for s, e in spans]
    return shorten(x, spans, cap)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("in_dir", type=Path)
    ap.add_argument("out_dir", type=Path)
    ap.add_argument("--cap", type=float, default=0.4)
    ap.add_argument("--no-denoise", action="store_true")
    a = ap.parse_args()
    before = after = 0
    for p in sorted(q for q in a.in_dir.rglob("*") if q.suffix.lower() in AUDIO):
        x = load(p)
        y = sender_chain(x, not a.no_denoise, a.cap)
        out = (a.out_dir / p.relative_to(a.in_dir)).with_suffix(".wav")
        out.parent.mkdir(parents=True, exist_ok=True)
        sf.write(out, np.clip(y, -1, 1), SR, subtype="PCM_16")
        before += len(x)
        after += len(y)
    print(f"cap {a.cap} s: {before / SR:.1f} s -> {after / SR:.1f} s ({1 - after / before:.0%} shorter) -> {a.out_dir}")


if __name__ == "__main__":
    main()
