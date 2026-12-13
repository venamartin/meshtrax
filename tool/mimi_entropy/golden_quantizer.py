# /// script
# requires-python = ">=3.10,<3.13"
# dependencies = ["ai-edge-litert", "numpy", "soundfile", "scipy"]
# ///
"""Golden vectors for traxvoice's VoiceQuantizer.

    uv run golden_quantizer.py <Kyutai LiteRT model dir> <a LibriSpeech .flac> out.json

Kyutai's encoder graphs on the first 2 s of the clip, then litert_mimi.py's
quantizer (identical to mimi_rvq_4cb.bin's first 4 codebooks): 10 frames of
latents [512 x 10], their codes, and the latents rebuilt from 2 and 4
codebooks. Dart must pick the same codes and rebuild to within float rounding.
"""
import base64, json, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from litert_mimi import Mimi, load_audio

m = Mimi(sys.argv[1])
x = load_audio(sys.argv[2])[:48000]
lat = m.embed(np.pad(x, (0, 48000 - len(x))))[:, :10].astype(np.float32)  # [512, 10]
codes = m.quantize(lat)  # [4, 10]
f32 = lambda a: base64.b64encode(np.ascontiguousarray(a, "<f4").tobytes()).decode()
json.dump({
    "clip": os.path.basename(sys.argv[2]), "frames": 10,
    "latents": f32(lat),
    "codes": codes.T.tolist(),
    "dequantized_2": f32(m.dequantize(codes[:2])),
    "dequantized_4": f32(m.dequantize(codes[:4])),
}, open(sys.argv[3], "w"))
print("codes", codes.T.tolist()[:3], "...")
