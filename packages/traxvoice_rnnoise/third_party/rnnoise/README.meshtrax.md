# RNNoise in MeshTrax

Xiph's RNNoise (https://github.com/xiph/rnnoise), BSD-3-Clause (`COPYING`),
at commit `70f1d256acd4b34a572f999a05c87bf00b67730d`, the commit pyrnnoise
0.4.6 builds, so the app's RNNoise matches the one the voice tables were made
with (`tool/mimi_entropy`).

Taken: `include/rnnoise.h`, the library's C sources and headers from `src/`
(and the headers of `src/x86/`),
and `src/rnnoise_data.h` from the model package
`rnnoise_data-0a8755f8e2d834eff6a54714ecc7d75f9932e845df35f8b59bc52a7cfe6e8b37.tar.gz`
(https://media.xiph.org/rnnoise/models/, SHA-256 as its name; the hash in
`model_version`).

One change: `rnnoise_model_from_buffer()` in `src/denoise.c` now sets
`model->file = NULL`. Upstream leaves it unset, so `rnnoise_model_free()`
calls `fclose()` on whatever was in that memory and crashes (still so on
Xiph's master, c93d8aee, 2025-02-01). Nothing else is changed.

Left out: `rnnoise_data.c` (78 MB of weights as C). What remains of it with
`USE_WEIGHTS_FILE` defined, its includes and `init_rnnoise()`, is
`src/rnnoise_data_init.c` (identical to the original after preprocessing with
that define). The library is built with
`USE_WEIGHTS_FILE` and loads the weights at run time from `weights_blob.bin`
(14,751,424 bytes, SHA-256
`1b99898350e75656c77d068162fea402afe51eff15dc751989b1e9f53b98bf91`), which
RNNoise's own `dump_weights_blob` (`src/write_weights.c`) wrote from that
`rnnoise_data.c`. The app downloads it with the voice models, hosted as
`rnnoise_weights_blob.bin`.
