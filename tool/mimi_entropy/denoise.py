# /// script
# requires-python = ">=3.10,<3.12"
# dependencies = [
#     "deepfilternet==0.5.6", "torch==2.3.1", "torchaudio==2.3.1", "numpy<2",
#     "soundfile", "scipy", "pyrnnoise", "noisereduce", "av",
# ]
# ///
"""Run a noise filter over a folder of audio, before Mimi (sender side only).

    uv run denoise.py <filter> <in dir> <out dir> [--jobs 20]

Writes 24 kHz 16-bit WAVs with the same relative paths. Runs in its own
environment (DeepFilterNet needs torch 2.3), on the CPU. Filters:

  hpf       4th-order Butterworth high-pass at 100 Hz (wind and handling rumble)
  nr        noisereduce spectral gating, non-stationary, 80% reduction
  rnnoise   RNNoise (Xiph), 48 kHz inside
  df        DeepFilterNet 3, full suppression, 48 kHz inside
  df12      DeepFilterNet 3, at most 12 dB of suppression
  df24      DeepFilterNet 3, at most 24 dB
  hpf+df    hpf, then df
  hpf+df12  hpf, then df12
  norm      gain so loud speech (95th percentile of 20 ms loudness) sits at -16 dBFS
  df+norm   df, then norm
"""

import argparse
import os
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
import soundfile as sf
from scipy.signal import butter, resample_poly, sosfiltfilt

SR = 24000
AUDIO = {".flac", ".wav", ".ogg", ".mp3", ".m4a", ".aac", ".opus"}
_df = None


def load(p):
    if p.suffix.lower() in {".flac", ".wav", ".ogg"}:
        x, sr = sf.read(p, dtype="float32", always_2d=True)
        x = x.mean(axis=1)
    else:
        import av

        with av.open(str(p)) as f:
            rs = av.AudioResampler(format="flt", layout="mono", rate=SR)
            x = np.concatenate([r.to_ndarray().reshape(-1) for fr in f.decode(audio=0) for r in rs.resample(fr)]
                               + [r.to_ndarray().reshape(-1) for r in rs.resample(None)])
        sr = SR
    if sr != SR:
        g = np.gcd(sr, SR)
        x = resample_poly(x, SR // g, sr // g)
    return x.astype(np.float32)


def hpf(x):
    return sosfiltfilt(butter(4, 100, "highpass", fs=SR, output="sos"), x).astype(np.float32)


def nr(x):
    import noisereduce

    return noisereduce.reduce_noise(y=x, sr=SR, stationary=False, prop_decrease=0.8).astype(np.float32)


def rnnoise(x):
    from pyrnnoise import RNNoise

    d = RNNoise(SR)
    pcm = np.clip(x * 32767, -32768, 32767).astype(np.int16)
    out = [np.asarray(fr).reshape(-1) for _, fr in d.denoise_chunk(pcm, partial=True)]
    y = np.concatenate(out).astype(np.float32) / 32767
    return np.pad(y, (0, max(0, len(x) - len(y))))[: len(x)]


def df(x, atten=None):
    global _df
    import torch
    from df.enhance import enhance, init_df

    if _df is None:
        torch.set_num_threads(1)
        _df = init_df(log_level="ERROR")[:2]
    model, state = _df
    x48 = resample_poly(x, 2, 1).astype(np.float32)
    y = enhance(model, state, torch.from_numpy(x48)[None], atten_lim_db=atten)[0].numpy()
    return resample_poly(y, 1, 2).astype(np.float32)[: len(x)]


def norm(x):
    n = len(x) // 480
    db = 20 * np.log10(np.sqrt(np.mean(x[: n * 480].reshape(n, 480) ** 2, axis=1)) + 1e-9)
    y = x * 10 ** ((-16 - np.percentile(db, 95)) / 20)
    peak = np.abs(y).max()
    return (y / peak * 0.99 if peak > 0.99 else y).astype(np.float32)


FILTERS = {
    "hpf": hpf,
    "nr": nr,
    "rnnoise": rnnoise,
    "df": df,
    "df12": lambda x: df(x, 12),
    "df24": lambda x: df(x, 24),
    "hpf+df": lambda x: df(hpf(x)),
    "hpf+df12": lambda x: df(hpf(x), 12),
    "norm": norm,
    "df+norm": lambda x: norm(df(x)),
}


def job(args):
    name, src, dst = args
    if dst.exists():
        return
    y = FILTERS[name](load(src))
    dst.parent.mkdir(parents=True, exist_ok=True)
    sf.write(dst, np.clip(y, -1, 1), SR, subtype="PCM_16")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("filter", choices=FILTERS)
    ap.add_argument("in_dir", type=Path)
    ap.add_argument("out_dir", type=Path)
    ap.add_argument("--jobs", type=int, default=min(20, os.cpu_count()))
    a = ap.parse_args()
    files = sorted(p for p in a.in_dir.rglob("*") if p.suffix.lower() in AUDIO)
    work = [(a.filter, p, (a.out_dir / p.relative_to(a.in_dir)).with_suffix(".wav")) for p in files]
    with ProcessPoolExecutor(a.jobs) as ex:
        list(ex.map(job, work, chunksize=4))
    print(f"{a.filter}: {len(files)} files -> {a.out_dir}")


if __name__ == "__main__":
    main()
