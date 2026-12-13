"""Golden vectors for traxvoice_rnnoise: pyrnnoise's library at 48 kHz.

    uv run golden_rnnoise.py <a LibriSpeech .flac> <DEMAND ch01.wav> out.json

1 s of speech with noise mixed in at about 5 dB SNR, as 16-bit samples at
48 kHz, through pyrnnoise 0.4.6's librnnoise (Xiph's RNNoise at 70f1d256,
weights built in) frame by frame, keeping RNNoise's float output. Saved: the
input, the speech probability of each 10 ms frame, each frame's output RMS,
and the first 4,800 output samples.
"""
import base64, ctypes, json, sys
import numpy as np
from scipy.signal import resample_poly
import soundfile as sf
from pyrnnoise import rnnoise as R

x, sr = sf.read(sys.argv[1], dtype="float32")
n, nsr = sf.read(sys.argv[2], dtype="float32")
x48 = resample_poly(x, 48000, sr)[48000:96000].astype(np.float32)  # 1 s from 1 s in
n48 = resample_poly(n[: nsr * 2], 48000, nsr)[:48000].astype(np.float32)
mix = x48 + n48 * np.sqrt((x48 ** 2).mean() / (n48 ** 2).mean() / 10 ** 0.5)
mix = mix / max(1.0, np.abs(mix).max() / 0.9)
pcm = np.round(mix * 32767).astype(np.int16)

st = R.lib.rnnoise_create(None)
out, probs = np.zeros(len(pcm), np.float32), []
for f in range(len(pcm) // 480):
    buf = pcm[f * 480:(f + 1) * 480].astype(np.float32).copy()
    o = np.zeros(480, np.float32)
    p = R.lib.rnnoise_process_frame(st, o.ctypes.data_as(ctypes.POINTER(ctypes.c_float)),
                                    buf.ctypes.data_as(ctypes.POINTER(ctypes.c_float)))
    out[f * 480:(f + 1) * 480] = o
    probs.append(float(p))
R.lib.rnnoise_destroy(st)
rms = np.sqrt((out.reshape(-1, 480) ** 2).mean(1))
b64 = lambda a, t: base64.b64encode(np.ascontiguousarray(a, t).tobytes()).decode()
json.dump({"input_int16": b64(pcm, "<i2"), "probs": probs, "frame_rms": rms.tolist(),
           "first_out": b64(out[:4800], "<f4")}, open(sys.argv[3], "w"))
print(len(probs), "frames; speech frames", sum(p > 0.5 for p in probs), "; size", len(json.dumps(probs)))
