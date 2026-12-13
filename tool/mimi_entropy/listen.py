"""Step 1 sanity check: round-trip a few clips through Mimi at 2, 3 and 4 codebooks.

    uv run listen.py <out dir> <audio file>...

Writes <name>_orig.wav and <name>_cb2.wav, _cb3.wav, _cb4.wav (24 kHz mono) for listening.
Keep the out dir outside the repository.
"""

import sys
from pathlib import Path

import numpy as np
import soundfile as sf
import torch
from transformers import MimiModel

from encode import SR, load


def main():
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    dev = "cuda" if torch.cuda.is_available() else "cpu"
    model = MimiModel.from_pretrained("kyutai/mimi").to(dev).eval()
    for p in map(Path, sys.argv[2:]):
        x = load(p)
        sf.write(out / f"{p.stem}_orig.wav", x, SR)
        with torch.no_grad():
            codes = model.encode(torch.from_numpy(x)[None, None].to(dev), num_quantizers=4).audio_codes
            for n in (2, 3, 4):
                y = model.decode(codes[:, :n]).audio_values[0, 0].cpu().numpy()
                sf.write(out / f"{p.stem}_cb{n}.wav", y[: len(x)].astype(np.float32), SR)
        print(p.stem, f"{len(x) / SR:.1f} s")


if __name__ == "__main__":
    main()
