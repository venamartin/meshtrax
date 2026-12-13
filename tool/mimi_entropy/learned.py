"""Step 9 (reference only): a small learned model over the tokens, as LMCodec does.

    uv run learned.py <train.npz> <test.npz> [--ncb 2] [--epochs 6]

A GRU reads past frames (all codebooks) and predicts codebook 1, then each
higher codebook given the lower ones in the same frame. Reports test
cross-entropy in bits per index. Not for the app: a float model in the coding
path must give bit-identical probabilities on every phone.
"""

import argparse

import numpy as np
import torch
from torch import nn

from models import N, load_clips


class TokenLM(nn.Module):
    def __init__(self, ncb, d=256):
        super().__init__()
        self.ncb = ncb
        self.emb = nn.ModuleList(nn.Embedding(N + 1, d) for _ in range(ncb))  # N = start token
        self.gru = nn.GRU(d, d, num_layers=2, batch_first=True, dropout=0.1)
        self.inner = nn.ModuleList(nn.Embedding(N, d) for _ in range(ncb - 1))
        self.heads = nn.ModuleList(nn.Sequential(nn.Linear(d, d), nn.GELU(), nn.Linear(d, N)) for _ in range(ncb))

    def forward(self, x):  # x: (B, T, ncb) tokens
        B, T, _ = x.shape
        prev = torch.cat([torch.full_like(x[:, :1], N), x[:, :-1]], 1)
        h, _ = self.gru(sum(e(prev[..., k]) for k, e in enumerate(self.emb)))
        logits, ctx = [], h
        for k in range(self.ncb):
            logits.append(self.heads[k](ctx))
            if k < self.ncb - 1:
                ctx = ctx + self.inner[k](x[..., k])
        return logits


def clip_tensors(clips, ncb):
    return [torch.from_numpy(c[:ncb].T.copy()) for c, _ in clips]


def batches(seqs, length, bs, rng):
    chunks = [s[i:i + length] for s in seqs for i in range(0, len(s), length) if len(s[i:i + length]) >= 8]
    rng.shuffle(chunks)
    for i in range(0, len(chunks), bs):
        yield nn.utils.rnn.pad_sequence(chunks[i:i + bs], batch_first=True, padding_value=-1)


def evaluate(model, seqs):
    model.eval()
    tot, n = np.zeros(model.ncb), 0
    with torch.no_grad():
        for s in seqs:  # whole clips, starting from the start token like a voice note
            x = s[None]
            for k, lg in enumerate(model(x)):
                tot[k] += nn.functional.cross_entropy(lg[0], x[0, :, k], reduction="sum").item()
            n += len(s)
    return tot / n / np.log(2)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("train")
    ap.add_argument("test")
    ap.add_argument("--ncb", type=int, default=2)
    ap.add_argument("--epochs", type=int, default=6)
    a = ap.parse_args()
    torch.manual_seed(0)
    rng = np.random.default_rng(0)
    tr = clip_tensors(load_clips(a.train)[0], a.ncb)
    te = clip_tensors(load_clips(a.test)[0], a.ncb)
    model = TokenLM(a.ncb)
    opt = torch.optim.AdamW(model.parameters(), lr=2e-3, weight_decay=0.05)
    for ep in range(a.epochs):
        model.train()
        for x in batches(tr, 128, 32, rng):
            mask = x[..., 0] >= 0
            xi = x.clamp(min=0)
            loss = sum(nn.functional.cross_entropy(lg[mask], xi[..., k][mask]) for k, lg in enumerate(model(xi)))
            opt.zero_grad()
            loss.backward()
            opt.step()
        print(f"epoch {ep + 1}: test bits/index {np.round(evaluate(model, te), 3)}", flush=True)


if __name__ == "__main__":
    main()
