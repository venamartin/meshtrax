# /// script
# requires-python = ">=3.11,<3.13"
# dependencies = ["litert-torch", "transformers", "numpy"]
# ///
"""Export Mimi's encoder or decoder to LiteRT at a fixed length (litert-torch).

    uv run export_mimi.py <out dir> --part encoder|decoder --seconds 20 [--fp16]

Encoder: audio [1, 1, seconds * 24000] at 24 kHz -> latents [1, 512, frames],
the quantizer's input (the app quantizes them, as litert_mimi.py does).
Decoder: the quantizer's output [1, 512, frames] -> audio [1, 1, frames * 1920].
frames = seconds * 12.5. Kyutai's LiteRT export is fixed at 2 s, too short for
both halves (docs/technical/voice-plan.md): the app runs 20 s windows with 4 s
of context on both sides. Writes mimi_<part>_<seconds>s[_fp16].tflite and
checks it against PyTorch.
"""

import argparse
import math
import os

import numpy as np
import torch
from transformers import MimiModel


def static_padding(model):
    """Transformers keeps Mimi's conv strides and paddings as tensors; the
    converter needs them as plain numbers."""
    from transformers.models.mimi import modeling_mimi as mm

    for mod in model.modules():
        if isinstance(mod, mm.MimiConv1d):
            k = (mod.conv.kernel_size[0] - 1) * mod.conv.dilation[0] + 1
            st = mod.conv.stride[0]
            for name in ("stride", "kernel_size", "padding_total"):
                mod._buffers.pop(name, None)
            mod.stride, mod.kernel_size, mod.padding_total = st, k, k - st
            mod.padding_right = (k - st) // 2
            mod.padding_left = (k - st) - mod.padding_right
    meta = [n for n, b in model.named_buffers() if b.is_meta] + [n for n, p in model.named_parameters() if p.is_meta]
    assert not meta, f"tensors with no values after loading: {meta[:8]}"

    def extra_padding(self, hidden_states):
        length = hidden_states.shape[-1]
        n_frames = math.ceil((length - self.kernel_size + self.padding_total) / self.stride + 1) - 1
        return n_frames * self.stride + self.kernel_size - self.padding_total - length

    mm.MimiConv1d._get_extra_padding_for_conv1d = extra_padding


class Decoder(torch.nn.Module):
    def __init__(self, mimi):
        super().__init__()
        self.dec = mimi.decoder

    def forward(self, latents):
        return self.dec(latents, use_cache=False).audio_values


class Encoder(torch.nn.Module):
    def __init__(self, mimi):
        super().__init__()
        self.enc = mimi.encoder

    def forward(self, audio):
        return self.enc(audio, use_streaming=False).latents


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("--part", choices=["encoder", "decoder"], required=True)
    ap.add_argument("--seconds", type=float, default=20)
    ap.add_argument("--fp16", action="store_true")
    a = ap.parse_args()
    import litert_torch

    frames = int(round(a.seconds * 12.5))
    mimi = MimiModel.from_pretrained("kyutai/mimi", attn_implementation="eager").eval()
    model = (Encoder if a.part == "encoder" else Decoder)(mimi).eval()
    static_padding(model)
    torch.manual_seed(0)
    if a.part == "encoder":
        t = torch.arange(frames * 1920) / 24000
        x = (0.3 * torch.sin(2 * torch.pi * 220 * t) + 0.05 * torch.randn(frames * 1920))[None, None]
    else:
        x = torch.randn(1, 512, frames) * 2
    with torch.no_grad():
        ref = model(x).numpy()
    kwargs = {}
    if a.fp16:
        from litert_torch.generative.quantize import quant_recipes

        kwargs["quant_config"] = quant_recipes.full_fp16_recipe()
    edge = litert_torch.convert(model, (x,), **kwargs)
    name = f"mimi_{a.part}_{a.seconds:g}s{'_fp16' if a.fp16 else ''}.tflite"
    path = os.path.join(a.out, name)
    edge.export(path)
    # check the written file itself (litert-torch can't run its fp16 models)
    from ai_edge_litert.interpreter import Interpreter

    it = Interpreter(model_path=path, num_threads=8)
    it.allocate_tensors()
    it.set_tensor(it.get_input_details()[0]["index"], x.numpy())
    it.invoke()
    got = it.get_tensor(it.get_output_details()[0]["index"])
    err = np.abs(got - ref).max()
    snr = 10 * np.log10((ref ** 2).mean() / ((got - ref) ** 2).mean())
    print(f"{name}: {os.path.getsize(path) / 1e6:.1f} MB, out {got.shape}, max abs err {err:.2e}, SNR vs PyTorch {snr:.1f} dB")


if __name__ == "__main__":
    main()
