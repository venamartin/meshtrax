"""Encode audio files to Mimi tokens (first 4 codebooks) and save them as one .npz.

    uv run encode.py <audio dir> <out.npz> [--max-minutes M] [--noise DIR... --snr LO HI]

--noise mixes recorded noise into every clip before encoding: one of the
given folders' ch01.wav (DEMAND layout), a random stretch, at a random SNR in
[LO, HI] dB. The choice is seeded by the clip's file name, so a run repeats
exactly. Nothing is written but the tokens.

Each file is one clip (one voice note). Saved arrays:
  codes    int16 (4, total_frames)  codebook indices, clips back to back
  starts   int64 (clips + 1,)       clip i is codes[:, starts[i]:starts[i+1]]
  rms_db   float32 (total_frames,)  each frame's loudness, for the silence step
  names    str (clips,)             file path relative to the audio dir
"""

import argparse
import hashlib
from pathlib import Path

import av
import numpy as np
import soundfile as sf
import torch
from scipy.signal import resample_poly
from transformers import MimiModel

SR = 24000
FRAME = 1920  # samples per Mimi frame at 12.5 Hz
CODEBOOKS = 4
AUDIO = {".flac", ".wav", ".ogg", ".mp3", ".m4a", ".aac", ".opus", ".3gp", ".amr", ".webm"}


def load(path: Path) -> np.ndarray:
    """24 kHz mono float32."""
    if path.suffix.lower() in {".flac", ".wav", ".ogg"}:
        x, sr = sf.read(path, dtype="float32", always_2d=True)
        x = x.mean(axis=1)
        if sr != SR:
            g = np.gcd(sr, SR)
            x = resample_poly(x, SR // g, sr // g).astype(np.float32)
        return x
    # phone formats (m4a, aac, opus, ...): PyAV bundles FFmpeg's decoders
    with av.open(str(path)) as f:
        rs = av.AudioResampler(format="flt", layout="mono", rate=SR)
        chunks = [r.to_ndarray().reshape(-1) for fr in f.decode(audio=0) for r in rs.resample(fr)]
        chunks += [r.to_ndarray().reshape(-1) for r in rs.resample(None)]
    return np.concatenate(chunks).astype(np.float32)


def mix_noise(x, name, noises, snr_lo, snr_hi):
    rng = np.random.default_rng(int.from_bytes(hashlib.sha256(name.encode()).digest()[:8], "little"))
    n = noises[rng.integers(len(noises))]
    start = rng.integers(0, len(n) - len(x)) if len(n) > len(x) else 0
    n = np.resize(n[start:], len(x))
    snr = rng.uniform(snr_lo, snr_hi)
    gain = np.sqrt(np.mean(x ** 2) / (np.mean(n ** 2) + 1e-12) / 10 ** (snr / 10))
    y = x + gain * n
    peak = np.abs(y).max()
    return (y / peak * 0.99 if peak > 0.99 else y).astype(np.float32)


def frame_rms_db(x: np.ndarray, frames: int) -> np.ndarray:
    x = np.pad(x, (0, frames * FRAME - len(x)))
    rms = np.sqrt(np.mean(x.reshape(frames, FRAME) ** 2, axis=1))
    return (20 * np.log10(rms + 1e-9)).astype(np.float32)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("audio_dir", type=Path)
    ap.add_argument("out", type=Path)
    ap.add_argument("--max-minutes", type=float, default=None)
    ap.add_argument("--noise", type=Path, nargs="+", default=[])
    ap.add_argument("--snr", type=float, nargs=2, default=(0, 20))
    a = ap.parse_args()
    noises = [load(d / "ch01.wav") for d in a.noise]

    dev = "cuda" if torch.cuda.is_available() else "cpu"
    model = MimiModel.from_pretrained("kyutai/mimi").to(dev).eval()

    files = sorted(p for p in a.audio_dir.rglob("*") if p.suffix.lower() in AUDIO)
    codes, rms, names, starts = [], [], [], [0]
    seconds = 0.0
    for i, p in enumerate(files):
        x = load(p)
        if noises:
            x = mix_noise(x, str(p.relative_to(a.audio_dir)), noises, *a.snr)
        with torch.no_grad():
            t = torch.from_numpy(x)[None, None].to(dev)
            c = model.encode(t, num_quantizers=CODEBOOKS).audio_codes[0].cpu().numpy()
        codes.append(c.astype(np.int16))
        rms.append(frame_rms_db(x, c.shape[1]))
        names.append(str(p.relative_to(a.audio_dir)))
        starts.append(starts[-1] + c.shape[1])
        seconds += len(x) / SR
        if i % 200 == 0:
            print(f"{i}/{len(files)}  {seconds / 60:.1f} min", flush=True)
        if a.max_minutes and seconds >= a.max_minutes * 60:
            break

    np.savez_compressed(
        a.out,
        codes=np.concatenate(codes, axis=1),
        starts=np.array(starts, dtype=np.int64),
        rms_db=np.concatenate(rms),
        names=np.array(names),
    )
    print(f"{len(names)} clips, {seconds / 60:.1f} min, {starts[-1]} frames -> {a.out}")


if __name__ == "__main__":
    main()
