# /// script
# requires-python = ">=3.10,<3.13"
# dependencies = ["ai-edge-litert", "numpy", "soundfile", "scipy"]
# ///
"""Mimi through Kyutai's LiteRT export (litert-community/Mimi), as the app would run it.

    uv run litert_mimi.py encode <audio dir> <out.npz> --model <dir> [--mode chunk|overlap]
    uv run litert_mimi.py decode <tokens.npz> <out dir> --model <dir> [--mode chunk|overlap] [--ncb 2]

The graphs are fixed at 2 s (48,000 samples in, 25 frames out). The quantizer
(mimi_rvq.bin) runs here: codebook 1 is the semantic quantizer, 2-4 the first
acoustic ones (residual), each the nearest entry by Euclidean distance.

Modes:
  chunk    2 s pieces, each on its own (the last one padded with silence).
  overlap  windows step 0.96 s (12 frames); each keeps its last 12 frames and
           uses the 13 before as context (the first window keeps all 25).
           Twice the work, but each frame has at least 1 s of left context.
Output .npz has the layout encode.py writes, so the other tools read it.
"""

import argparse
import os
from pathlib import Path

import numpy as np
import soundfile as sf
from scipy.signal import resample_poly

SR = 24000
WIN = 48000  # 2 s
FRAMES = 25
STEP = 12  # frames per overlapping window kept
HOP = 1920  # samples per frame
NCB = 4


class Mimi:
    def __init__(self, model_dir, threads=8):
        from ai_edge_litert.interpreter import Interpreter

        def load(name):
            it = Interpreter(model_path=os.path.join(model_dir, name), num_threads=threads)
            it.allocate_tensors()
            return it

        self.enc_conv = load("mimi_enc_conv_fp16.tflite")
        self.enc_tx = load("mimi_enc_tx_fp16.tflite")
        self.dec_tx = load("mimi_dec_tx_fp16.tflite")
        self.deconly = load("mimi_deconly_fp16.tflite")
        raw = np.fromfile(os.path.join(model_dir, "mimi_rvq.bin"), dtype="<f4")
        o = 0

        def take(*shape):
            nonlocal o
            n = int(np.prod(shape))
            a = raw[o : o + n].reshape(shape)
            o += n
            return a

        self.sem_win, self.aco_win = take(256, 512), take(256, 512)
        self.sem_wout, self.aco_wout = take(512, 256), take(512, 256)
        self.cbs = [take(2048, 256)] + [take(2048, 256) for _ in range(NCB - 1)]

    @staticmethod
    def run(it, x):
        it.set_tensor(it.get_input_details()[0]["index"], x.astype(np.float32))
        it.invoke()
        return it.get_tensor(it.get_output_details()[0]["index"])

    def embed(self, audio48000):
        feat = self.run(self.enc_conv, audio48000[None, None])  # [1,512,50]
        return self.run(self.enc_tx, feat.transpose(0, 2, 1))[0]  # [512,25]

    def quantize(self, emb):
        """emb [512,T] -> codes [NCB,T]."""
        out = []
        z = self.sem_win @ emb
        out.append(self._nearest(z, self.cbs[0]))
        r = self.aco_win @ emb
        for cb in self.cbs[1:]:
            c = self._nearest(r, cb)
            r = r - cb[c].T
            out.append(c)
        return np.stack(out)

    @staticmethod
    def _nearest(z, cb):
        # |z - e|^2 = |z|^2 - 2 z.e + |e|^2 ; the app does the same sum in Dart
        d = (cb ** 2).sum(1)[:, None] - 2 * cb @ z
        return d.argmin(0)

    def dequantize(self, codes):
        """codes [n,T] (n = 2..4) -> emb [512,T]."""
        q = self.sem_wout @ self.cbs[0][codes[0]].T
        if len(codes) > 1:
            acc = sum(self.cbs[k][codes[k]] for k in range(1, len(codes))).T
            q = q + self.aco_wout @ acc
        return q

    def synth(self, emb25):
        conv_in = self.run(self.dec_tx, emb25[None])  # [1,512,50]
        return self.run(self.deconly, conv_in)[0, 0]  # [48000]


def encode_clip(m, x, mode):
    T = -(-len(x) // HOP)
    if mode == "chunk":
        out = []
        for s in range(0, T * HOP, WIN):
            w = np.zeros(WIN, np.float32)
            piece = x[s : s + WIN]
            w[: len(piece)] = piece
            out.append(m.quantize(m.embed(w)))
        return np.concatenate(out, axis=1)[:, :T]
    out, k = [], 0
    while True:
        start = k * STEP
        w = np.zeros(WIN, np.float32)
        piece = x[start * HOP : start * HOP + WIN]
        w[: len(piece)] = piece
        codes = m.quantize(m.embed(w))
        out.append(codes if k == 0 else codes[:, FRAMES - STEP :])
        if start + FRAMES >= T:
            break
        k += 1
    return np.concatenate(out, axis=1)[:, :T]


def decode_clip(m, codes, mode):
    T = codes.shape[1]
    if mode == "chunk":
        out = []
        for s in range(0, T, FRAMES):
            c = codes[:, s : s + FRAMES]
            c = np.pad(c, ((0, 0), (0, FRAMES - c.shape[1])))
            out.append(m.synth(m.dequantize(c)))
        return np.concatenate(out)[: T * HOP]
    out, k = [], 0
    while True:
        start = k * STEP
        c = codes[:, start : start + FRAMES]
        c = np.pad(c, ((0, 0), (0, FRAMES - c.shape[1])))
        y = m.synth(m.dequantize(c))
        out.append(y if k == 0 else y[(FRAMES - STEP) * HOP :])
        if start + FRAMES >= T:
            break
        k += 1
    return np.concatenate(out)[: T * HOP]


def decode_windows(m, codes, keep=STEP, xfade=0):
    """Overlapping 2 s windows stepping `keep` frames; each window's later frames
    are used. With xfade > 0, neighbouring windows are crossfaded (linear) over
    xfade frames ending where the next window's kept part starts, instead of
    cut. Needs keep + xfade <= 25."""
    T = codes.shape[1]
    assert keep + xfade <= FRAMES
    out = np.zeros(T * HOP, np.float32)
    weight = np.zeros(T * HOP, np.float32)
    k = 0
    while True:
        start = k * keep
        c = codes[:, start : start + FRAMES]
        n = c.shape[1]
        y = m.synth(m.dequantize(np.pad(c, ((0, 0), (0, FRAMES - n)))))[: n * HOP]
        w = np.ones(n * HOP, np.float32)
        last = start + FRAMES >= T
        if k > 0:  # fade in over [25-keep-xfade, 25-keep), nothing before
            lo, hi = (FRAMES - keep - xfade) * HOP, (FRAMES - keep) * HOP
            w[:lo] = 0
            if xfade:
                w[lo:hi] = np.linspace(0, 1, hi - lo, endpoint=False) + 0.5 / (hi - lo)
        if not last and xfade:  # fade out over the last xfade frames
            lo = (FRAMES - xfade) * HOP
            w[lo:] = np.minimum(w[lo:], 1 - (np.linspace(0, 1, n * HOP - lo, endpoint=False) + 0.5 / (n * HOP - lo)))
        elif not last:  # hard cut: the next window takes over at frame 25 - 0
            pass
        out[start * HOP : start * HOP + n * HOP] += y * w
        weight[start * HOP : start * HOP + n * HOP] += w
        if last:
            break
        k += 1
    if not xfade:  # hard cut: later windows overwrite
        out[:] = 0
        weight[:] = 0
        k = 0
        while True:
            start = k * keep
            c = codes[:, start : start + FRAMES]
            n = c.shape[1]
            y = m.synth(m.dequantize(np.pad(c, ((0, 0), (0, FRAMES - n)))))[: n * HOP]
            s = 0 if k == 0 else (FRAMES - keep) * HOP
            out[start * HOP + s : start * HOP + n * HOP] = y[s:]
            if start + FRAMES >= T:
                break
            k += 1
        return out
    return out / np.maximum(weight, 1e-6)


def encode_long(m, x, graph_path, context=50, threads=8, ncb=4):
    """Encode with our own long encoder graph (export_mimi.py --part encoder):
    windows of the graph's length, each starting `context` frames before the
    previous one ends and keeping the frames after them (the first keeps all),
    as the app's MimiEncoder does."""
    from ai_edge_litert.interpreter import Interpreter

    it = Interpreter(model_path=graph_path, num_threads=threads)
    it.allocate_tensors()
    F = it.get_output_details()[0]["shape"][2]
    keep = F - context
    T = -(-len(x) // HOP)
    out, k = [], 0
    while True:
        start = k * keep
        w = np.zeros(F * HOP, np.float32)
        piece = x[start * HOP : start * HOP + F * HOP]
        w[: len(piece)] = piece
        lat = m.run(it, w[None, None])[0]  # [512, F]
        codes = m.quantize(lat)[:ncb]
        out.append(codes if k == 0 else codes[:, context:])
        if start + F >= T:
            break
        k += 1
    return np.concatenate(out, axis=1)[:, :T]


def decode_long(m, codes, graph_path, context=50, threads=8):
    """Decode with our own long decoder graph (export_mimi.py --part decoder): one run for a
    note that fits, else windows of the graph's length, each new window starting
    `context` frames before the previous one ends."""
    from ai_edge_litert.interpreter import Interpreter
    import time

    it = Interpreter(model_path=graph_path, num_threads=threads)
    it.allocate_tensors()
    F = it.get_input_details()[0]["shape"][2]
    keep = F - context
    T = codes.shape[1]
    out = np.zeros(T * HOP, np.float32)
    k, t0 = 0, time.time()
    while True:
        start = k * keep
        c = codes[:, start : start + F]
        n = c.shape[1]
        emb = m.dequantize(np.pad(c, ((0, 0), (0, F - n))))
        y = m.run(it, emb[None])[0, 0][: n * HOP]
        s = 0 if k == 0 else context * HOP
        out[start * HOP + s : start * HOP + n * HOP] = y[s:]
        if start + F >= T:
            break
        k += 1
    return out, time.time() - t0, k + 1


def load_audio(p):
    x, sr = sf.read(p, dtype="float32", always_2d=True)
    x = x.mean(axis=1)
    if sr != SR:
        g = np.gcd(sr, SR)
        x = resample_poly(x, SR // g, sr // g).astype(np.float32)
    return x


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["encode", "decode"])
    ap.add_argument("src", type=Path)
    ap.add_argument("dst", type=Path)
    ap.add_argument("--model", required=True)
    ap.add_argument("--mode", choices=["chunk", "overlap"], default="chunk")
    ap.add_argument("--ncb", type=int, default=2)
    ap.add_argument("--limit", type=int, default=None)
    ap.add_argument("--keep", type=int, default=STEP, help="decode: frames kept per window")
    ap.add_argument("--xfade", type=int, default=0, help="decode: crossfade frames between windows")
    ap.add_argument("--graph", help="our own long encoder or decoder graph (export_mimi.py)")
    a = ap.parse_args()
    m = Mimi(a.model)
    if a.cmd == "encode":
        files = sorted(p for p in a.src.rglob("*") if p.suffix.lower() in {".wav", ".flac"})[: a.limit]
        codes, starts, names, rms = [], [0], [], []
        for p in files:
            x = load_audio(p)
            c = encode_long(m, x, a.graph) if a.graph else encode_clip(m, x, a.mode)
            codes.append(c.astype(np.int16))
            starts.append(starts[-1] + c.shape[1])
            names.append(str(p.relative_to(a.src)))
            xp = np.pad(x, (0, c.shape[1] * HOP - len(x)))[: c.shape[1] * HOP]
            rms.append((20 * np.log10(np.sqrt((xp.reshape(-1, HOP) ** 2).mean(1)) + 1e-9)).astype(np.float32))
        np.savez_compressed(a.dst, codes=np.concatenate(codes, axis=1), starts=np.array(starts),
                            rms_db=np.concatenate(rms), names=np.array(names))
        print(f"{len(files)} clips, {starts[-1]} frames ({a.mode}) -> {a.dst}")
    else:
        z = np.load(a.src)
        a.dst.mkdir(parents=True, exist_ok=True)
        for i, name in enumerate(z["names"][: a.limit]):
            c = z["codes"][: a.ncb, z["starts"][i] : z["starts"][i + 1]].astype(np.int64)
            if a.graph:
                y, secs, runs = decode_long(m, c, a.graph)
                tag = Path(a.graph).stem
                print(f"{name}: {c.shape[1] / 12.5:.1f} s of speech, {runs} run(s), {secs:.2f} s on the CPU")
            elif a.mode == "overlap":
                y = decode_windows(m, c, a.keep, a.xfade)
                tag = f"k{a.keep}x{a.xfade}"
            else:
                y, tag = decode_clip(m, c, "chunk"), "chunk"
            sf.write(a.dst / (Path(str(name)).stem + f"_litert_{tag}_cb{a.ncb}.wav"), y, SR)
        print("decoded ->", a.dst)


if __name__ == "__main__":
    main()
