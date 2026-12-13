"""Write mimi_rvq_4cb.bin, Mimi's quantizer for traxvoice's VoiceQuantizer, from PyTorch Mimi.

    uv run export_quantizer.py <out dir>

float32 little-endian, in order: semantic input projection [256 x 512],
acoustic input projection [256 x 512], semantic output projection [512 x 256],
acoustic output projection [512 x 256], then the semantic codebook and the
first 3 acoustic codebooks [2048 x 256] each (the codebooks as Mimi's
EuclideanCodebook computes them: embed_sum / cluster_usage).
"""
import hashlib, os, sys
import numpy as np
from transformers import MimiModel

q = MimiModel.from_pretrained("kyutai/mimi").eval().quantizer
sq, aq = q.semantic_residual_vector_quantizer, q.acoustic_residual_vector_quantizer
proj = lambda c: c.weight.detach().numpy().squeeze(-1)
def book(layer):
    cb = layer.codebook
    return cb.embed.detach().numpy() if hasattr(cb, "embed") else (cb.embed_sum / cb.cluster_usage.clamp(min=1e-5)[:, None]).detach().numpy()
parts = [proj(sq.input_proj), proj(aq.input_proj), proj(sq.output_proj), proj(aq.output_proj), book(sq.layers[0])] + [book(aq.layers[i]) for i in range(3)]
data = b"".join(np.ascontiguousarray(p, "<f4").tobytes() for p in parts)
path = os.path.join(sys.argv[1], "mimi_rvq_4cb.bin")
open(path, "wb").write(data)
print(path, len(data), hashlib.sha256(data).hexdigest())
