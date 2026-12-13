"""Steps 7-8: code test tokens with the real range coder, into 150-byte packets.

    uv run realcode.py models.pkl <test.npz>... --methods "Prev, cluster 64" --out real.json

Per packet body (the voice note format):
  byte 0  metadata: table id (bits 0-3; 0 = uncoded) | codebooks - 2 (bits 4-5)
          | 0 (bits 6-7)
  byte 1  frames in this packet
  then    range-coded bytes
The coder and the "previous frame" context restart in every packet and every
packet carries the metadata, so each packet decodes on its own: a lost packet
costs only its own seconds. Every packet is decoded and checked against the tokens. Also codes each
clip as one continuous stream (no restarts) to measure what independence costs.
"""

import argparse
import json
import pickle
from pathlib import Path

import numpy as np

from models import load_clips
from rangecoder import Decoder, Encoder

BODY = 150
FPS = 12.5
HEAD = 2  # metadata byte + frame count
TABLE_ID = 1  # the 400 h raw + RNNoise tables


def meta_byte(table_id, ncb):
    assert 0 <= table_id < 16 and 2 <= ncb <= 4
    return table_id | (ncb - 2) << 4


def read_meta(b):
    """(table id, codebooks) from a packet body's first byte."""
    assert b >> 6 == 0, "spare bits set: a newer format"
    return b & 0x0F, ((b >> 4) & 0x03) + 2


class Coder:
    """The codebook models of one method, as the app would hold them."""

    def __init__(self, models, ncb):
        self.m = models[:ncb]

    def encode_frame(self, enc, frame, prev, start):
        for k, s in enumerate(frame):
            p = prev[k] if prev is not None else 0
            for cum, freq, total in self.m[k].steps(s, p, frame[k - 1] if k else 0, start):
                enc.encode(cum, freq, total)

    def decode_frame(self, dec, prev, start):
        frame = []
        for k, m in enumerate(self.m):
            frame.append(m.decode(dec, prev[k] if prev is not None else 0, frame[k - 1] if k else 0, start))
        return frame


def packetize(coder, frames, table_id=TABLE_ID):
    """frames: (T, ncb) ints -> list of packet bodies."""
    meta = meta_byte(table_id, len(coder.m))
    bodies, enc, n = [], Encoder(), 0
    for t in range(len(frames)):
        prev = frames[t - 1] if n else None
        trial = enc.copy()
        coder.encode_frame(trial, frames[t], prev, n == 0)
        if n and (n == 255 or HEAD + len(trial.copy().finish()) > BODY):
            bodies.append(bytes([meta, n]) + enc.finish())
            enc, n = Encoder(), 0
            coder.encode_frame(enc, frames[t], None, True)
        else:
            enc = trial
        n += 1
    bodies.append(bytes([meta, n]) + enc.finish())
    assert all(len(b) <= BODY for b in bodies)
    return bodies


def decode_packet(coder, b):
    """One packet on its own -> its frames."""
    _, ncb = read_meta(b[0])
    assert ncb == len(coder.m)
    dec, prev, out = Decoder(b[HEAD:]), None, []
    for i in range(b[1]):
        prev = coder.decode_frame(dec, prev, i == 0)
        out.append(prev)
    return out


def depacketize(coder, bodies):
    out = []
    for b in bodies:
        dec, prev = Decoder(b[HEAD:]), None
        assert read_meta(b[0])[1] == len(coder.m)
        for i in range(b[1]):
            prev = coder.decode_frame(dec, prev, i == 0)
            out.append(prev)
    return out


def continuous(coder, frames):
    enc = Encoder()
    for t in range(len(frames)):
        coder.encode_frame(enc, frames[t], frames[t - 1] if t else None, t == 0)
    data = enc.finish()
    dec, prev, got = Decoder(data), None, []
    for t in range(len(frames)):
        prev = coder.decode_frame(dec, prev, t == 0)
        got.append(prev)
    return data, got


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("models")
    ap.add_argument("tests", nargs="+")
    ap.add_argument("--methods", nargs="+", required=True)
    ap.add_argument("--out", default="real.json")
    a = ap.parse_args()

    fitted = pickle.load(open(a.models, "rb"))
    results = {}
    for name in a.methods:
        for path in a.tests:
            clips, _ = load_clips(path)
            for ncb in (2, 4):
                coder = Coder(fitted[name], ncb)
                secs, body_bytes, cont_bytes, frames_total, bad = [], 0, 0, 0, 0
                for c, _ in clips:
                    frames = c[:ncb].T.tolist()
                    bodies = packetize(coder, frames)
                    bad += depacketize(coder, bodies) != frames
                    secs += [b[1] / FPS for b in bodies[:-1]]
                    body_bytes += sum(len(b) for b in bodies)
                    data, got = continuous(coder, frames)
                    bad += got != frames
                    cont_bytes += len(data)
                    frames_total += len(frames)
                secs = np.array(secs)
                r = {
                    "clips": len(clips),
                    "mismatched_clips": int(bad),
                    "packet_bits_per_frame": body_bytes * 8 / frames_total,
                    "stream_bits_per_frame": cont_bytes * 8 / frames_total,
                    "sec_per_packet_mean": float(secs.mean()),
                    "sec_per_packet_p5": float(np.percentile(secs, 5)),
                    "sec_per_packet_stream": frames_total / FPS / (cont_bytes / BODY),
                    "full_packets": len(secs),
                }
                results[f"{name} | {Path(path).stem}/{ncb}"] = r
                print(name, Path(path).stem, ncb, r, flush=True)
    Path(a.out).write_text(json.dumps(results, indent=1))


if __name__ == "__main__":
    main()
