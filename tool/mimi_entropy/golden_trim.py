"""Golden vectors for traxvoice's pause trimming (voicePauses, voiceShorten).

    uv run golden_trim.py ../../packages/traxvoice/test/golden/trim_vectors.json

pauses.py's vad_spans and shorten, at 4 kHz (frames of 40 samples, 10 ms) to
keep the file small, on a synthetic note: speech and pauses of set lengths,
noise in the pauses. Dart must give the same spans and samples (to 1e-6).
"""

import base64
import json
import sys

import numpy as np

import pauses

SR = 4000
pauses.SR, pauses.FADE, pauses.DELAY = SR, SR // 100, SR // 50
HOP = SR // 100

rng = np.random.default_rng(5)
# (seconds, speech?) — quiet start, a short pause, a long pause, a very long one, quiet end
plan = [(0.5, False), (0.6, True), (0.25, False), (0.5, True), (0.9, False), (0.4, True), (1.2, False), (0.5, True), (0.4, False)]
probs, audio = [], []
for secs, speech in plan:
    n = int(round(secs * 100))
    probs += list(rng.uniform(0.6, 1.0, n) if speech else rng.uniform(0.0, 0.3, n))
    t = np.arange(n * HOP) / SR
    audio.append((0.4 * np.sin(2 * np.pi * 220 * t) if speech else 0.01 * rng.standard_normal(n * HOP)).astype(np.float32))
probs[int(round(0.5 * 100)) + 60 + 25 + 50 + 40] = 0.9  # a lone speech blip inside the 0.9 s pause
x = np.concatenate(audio)
ends = np.arange(1, len(probs) + 1) * HOP
spans = pauses.vad_spans(np.array(probs), ends)
y = pauses.shorten(x, spans, 0.4)

f32 = lambda a: base64.b64encode(np.asarray(a, "<f4").tobytes()).decode()
json.dump({
    "sample_rate": SR, "frame_samples": HOP, "cap": 0.4,
    "probs": [float(p) for p in probs],
    "input": f32(x), "pauses": [[int(s), int(e)] for s, e in spans],
    "output": f32(y),
}, open(sys.argv[1], "w"))
print(len(x), "->", len(y), "samples;", len(spans), "pauses")
