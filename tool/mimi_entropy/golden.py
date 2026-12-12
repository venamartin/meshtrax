"""Export the recommended model's tables and golden test vectors for a Dart port.

    uv run golden.py models.pkl <test.npz> <tables.bin> golden.json --method "Sparse 400 h raw + RNNoise, min 1"

tables.bin (little-endian), all 4 codebooks; a voice note at n codebooks uses
the first n:
  "MXS1"                      magic
  u8   codebooks              4
  per codebook k:
    u8   source               0 = previous frame's index of codebook k, 1 = codebook k-1 this frame
    u16  parent[2048]         order-0 freqs, sum 32768, each >= 1
    u16  escape[2048]         escape count per context
    u32  offsets[2049]        context x owns entries [offsets[x], offsets[x+1])
    (u16 symbol, u16 count)[offsets[2048]]   sorted by symbol within each context

Coding one symbol s of codebook k (prev = this codebook's index in the previous
frame of the same packet, lower = codebook k-1's index in this frame):
  context x = prev (source 0; none on a packet's first frame) or lower (source 1).
  No context: code s with parent.
  Else the context's table is [counts..., escape], total = sum(counts) + escape:
  s in the list -> its interval; else the escape interval, then s with parent.
Packet body = [metadata] + [frame count] + range coder bytes (rangecoder.py).
Metadata: table id in bits 0-3 (0 = uncoded; these tables are id 1), codebooks
- 2 in bits 4-5, bits 6-7 zero. The coder restarts in every packet, so any
packet decodes on its own. golden.json's "packets" are the bodies, hex; each
"alone" case is one packet decoded without the others.
"""

import argparse
import hashlib
import json
import pickle

import numpy as np

from models import N, TOTAL, load_clips
from rangecoder import Decoder, Encoder
from realcode import Coder, packetize


def export(models, path):
    out = bytearray(b"MXS1") + bytes([len(models)])
    for m in models:
        parent = m.parent.tables
        assert parent.shape == (1, N) and parent.sum() == TOTAL, "parent must be order-0"
        out += bytes([0 if m.source == "prev" else 1])
        out += parent[0].astype("<u2").tobytes()
        assert m.escape.max() < 1 << 16 and m.counts.max() < 1 << 16
        out += m.escape.astype("<u2").tobytes()
        out += m.offsets.astype("<u4").tobytes()
        out += np.stack([m.syms, m.counts], 1).astype("<u2").tobytes()
    open(path, "wb").write(out)
    return hashlib.sha256(out).hexdigest(), len(out)


class FileModel:
    """Decoder built only from tables.bin, as a port would be."""

    def __init__(self, path):
        b = open(path, "rb").read()
        assert b[:4] == b"MXS1"
        self.cb, p = [], 5
        for _ in range(b[4]):
            src = b[p]
            p += 1
            parent = np.frombuffer(b, "<u2", N, p).astype(np.int64); p += 2 * N
            esc = np.frombuffer(b, "<u2", N, p).astype(np.int64); p += 2 * N
            off = np.frombuffer(b, "<u4", N + 1, p).astype(np.int64); p += 4 * (N + 1)
            ent = np.frombuffer(b, "<u2", 2 * off[-1], p).astype(np.int64).reshape(-1, 2); p += 4 * off[-1]
            self.cb.append((src, parent, np.concatenate([[0], np.cumsum(parent)]), esc, off, ent))
        assert p == len(b)

    def decode_packet(self, body, ncb):
        assert body[0] >> 6 == 0 and ((body[0] >> 4) & 3) + 2 == ncb
        dec, frames = Decoder(body[2:]), []
        for i in range(body[1]):
            frame = []
            for k, (src, parent, pcum, esc, off, ent) in enumerate(self.cb[:ncb]):
                x = (frames[-1][k] if i else None) if src == 0 else frame[k - 1]
                s = None
                if x is not None:
                    cnt = ent[off[x]:off[x + 1]]
                    cum = np.concatenate([[0], np.cumsum(cnt[:, 1])])
                    t = dec.target(int(cum[-1] + esc[x]))
                    if t < cum[-1]:
                        j = int(np.searchsorted(cum, t, side="right") - 1)
                        dec.consume(int(cum[j]), int(cnt[j, 1]))
                        s = int(cnt[j, 0])
                    else:
                        dec.consume(int(cum[-1]), int(esc[x]))
                if s is None:
                    t = dec.target(TOTAL)
                    s = int(np.searchsorted(pcum, t, side="right") - 1)
                    dec.consume(int(pcum[s]), int(parent[s]))
                frame.append(s)
            frames.append(frame)
        return frames


def coder_vectors():
    """Self-contained range coder vectors: small tables, no model file needed."""
    rng = np.random.default_rng(7)
    cases = []
    for freqs, n in [([1, 1], 16), ([60000, 5536], 40), ([3, 1, 4, 1, 5, 9, 2, 6], 50), ([1] * 2048, 6)]:
        total = sum(freqs)
        cum = np.concatenate([[0], np.cumsum(freqs)])
        syms = rng.choice(len(freqs), size=n, p=np.array(freqs) / total).tolist()
        e = Encoder()
        for s in syms:
            e.encode(int(cum[s]), freqs[s], total)
        data = e.finish()
        d = Decoder(data)
        back = []
        for _ in syms:
            s = int(np.searchsorted(cum, d.target(total), side="right") - 1)
            d.consume(int(cum[s]), freqs[s])
            back.append(s)
        assert back == syms
        cases.append({"freqs": freqs if len(freqs) < 100 else f"[1] * {len(freqs)}", "symbols": syms, "bytes": data.hex()})
    return cases


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("models")
    ap.add_argument("test")
    ap.add_argument("tables")
    ap.add_argument("out")
    ap.add_argument("--method", default="Sparse 400 h raw + RNNoise, min 1")
    a = ap.parse_args()

    models = pickle.load(open(a.models, "rb"))[a.method]
    sha, size = export(models, a.tables)
    fm = FileModel(a.tables)
    clips, names = load_clips(a.test)
    lens = np.array([c.shape[1] for c, _ in clips])
    picks = [int(np.argmin(lens)), int(np.argmin(abs(lens - 60))), int(np.argmax(lens))]
    rng = np.random.default_rng(3)
    vectors = []
    for ncb in (2, 4):
        coder = Coder(models, ncb)
        cases = [(str(names[i]), clips[i][0][:ncb].T.tolist()) for i in picks]
        # edge cases: one frame; a token held still (silence-like); the escape path everywhere
        cases += [("one frame", [[0] * ncb]), ("held token", [[1049, 1024, 7, 7][:ncb]] * 40),
                  ("rare tokens", rng.integers(0, N, (30, ncb)).tolist())]
        for label, frames in cases:
            bodies = packetize(coder, frames)
            assert sum((fm.decode_packet(b, ncb) for b in bodies), []) == frames
            vectors.append({"codebooks": ncb, "clip": label, "frames": frames, "packets": [b.hex() for b in bodies]})
            # every packet on its own (packet 0 and the repair lost): its own frames
            pos = 0
            for b in bodies:
                assert fm.decode_packet(b, ncb) == frames[pos:pos + b[1]]
                pos += b[1]
        long = [v for v in vectors if v["codebooks"] == ncb and len(v["packets"]) >= 3][0]
        b = bytes.fromhex(long["packets"][2])
        start = sum(bytes.fromhex(p)[1] for p in long["packets"][:2])
        vectors.append({"codebooks": ncb, "clip": long["clip"] + ", packet 2 alone", "frames": long["frames"][start:start + b[1]],
                        "packets": [b.hex()], "alone": True})

    json.dump({
        "method": a.method,
        "tables_sha256": sha,
        "tables_bytes": size,
        "range_coder": coder_vectors(),
        "model": vectors,
    }, open(a.out, "w"), indent=1)
    print(f"tables {size} bytes sha256 {sha}; {len(vectors)} model vectors, all decoded from the file")


if __name__ == "__main__":
    main()
