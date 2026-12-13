# mimi_entropy

Measures how much lossless entropy coding saves on Kyutai Mimi tokens (2, 3
and 4 codebooks) for MeshTrax voice notes. Results and the recommendation are in
[RESULTS.md](RESULTS.md). Nothing here is used by the app.

Keep audio, token files, fitted models and table files **outside the
repository**. The commands below use `$D` for that folder.

```bash
D=~/code/claude-repos/mimi-entropy-data
mkdir -p $D/librispeech && cd $D/librispeech
curl -LO https://www.openslr.org/resources/12/dev-clean.tar.gz && tar xzf dev-clean.tar.gz
curl -LO https://www.openslr.org/resources/12/test-clean.tar.gz && tar xzf test-clean.tar.gz
curl -LO https://openslr.elda.org/resources/12/train-clean-100.tar.gz && tar xzf train-clean-100.tar.gz
mkdir -p $D/demand && cd $D/demand   # DEMAND noise, CC BY 4.0, zenodo.org/records/1227121
for n in STRAFFIC NFIELD NPARK SCAFE SPSQUARE PCAFETER; do
  curl -L -o $n.zip "https://zenodo.org/records/1227121/files/${n}_48k.zip?download=1" && unzip -q $n.zip && rm $n.zip
done
cd -   # back to tool/mimi_entropy
```

| Step | Command | What it does |
|---|---|---|
| tokens | `uv run encode.py $D/librispeech/LibriSpeech/dev-clean $D/dev-clean.npz` | Audio → Mimi tokens (first 4 codebooks), one clip per file, plus frame loudness. Same for `test-clean` and for a folder of your own recordings (phone formats such as m4a are read with PyAV). |
| 1 | `uv run listen.py $D/listen <audio files>` | Writes `_orig`, `_cb2`, `_cb3` and `_cb4` WAVs for listening. |
| 2-6, 8 | `uv run measure.py $D/dev-clean.npz $D/test-clean.npz [$D/noisy.npz] --out $D/results.json --models $D/models.pkl` | Fits every method on the first file and estimates bits/index, bps and seconds per 150-byte packet on each test file, plus silence trimming. |
| 7-8 | `uv run realcode.py $D/models.pkl $D/test-clean.npz --methods "Sparse, order-0 parents"` | Codes the test set with the integer range coder into packets, decodes and checks every token, and compares with one continuous stream. |
| 9 | `uv run learned.py $D/dev-clean.npz $D/test-clean.npz --ncb 2` | Small GRU over the tokens: a reference upper bound only. |
| noise | `uv run encode.py $L/train-clean-100 $D/train100-noisy.npz --noise $D/demand/{STRAFFIC,NFIELD,NPARK,SCAFE} --snr 0 20` | The same speech with recorded noise mixed in (seeded, so it repeats). Test sets the same way with `SPSQUARE` or `PCAFETER`, which training never hears. |
| split | `uv run split.py <recording> <out dir>` | Cuts one long recording at its pauses (measured from the noise floor) into voice-note-sized WAVs. |
| compare | `uv run compare.py --train clean100=$D/train100-clean.npz both200=$D/train100-clean.npz,$D/train100-noisy.npz --test clean=... cafe=...` | The recommended method's tables from each training set, at several min counts, on each test set. |
| chain | `uv run encode.py $L/train-clean-100 $D/train100-noisy-rnn.npz --noise ... --rnnoise --trim 0.4` | The same, through the app's sender chain (pauses.py: RNNoise, pauses trimmed by RNNoise's VAD). Workers run on all cores beside the GPU. |
| tables | `uv run build_tables.py $D/models200.pkl "Sparse 400 h raw + RNNoise, min 1" $D/train100-{clean,noisy}.npz $D/train100-{clean,noisy}-rnn.npz` | Builds the final tables. |
| golden | `uv run golden_trim.py ../../packages/traxvoice/test/golden/trim_vectors.json`; `uv run golden_quantizer.py <Kyutai LiteRT dir> <a LibriSpeech .flac> ../../packages/traxvoice/test/golden/quantizer_vectors.json` | Golden vectors for traxvoice's trimming and quantizer. `golden_rnnoise.py <.flac> <DEMAND ch01.wav> ../../packages/traxvoice_rnnoise/test/golden/rnnoise_vectors.json` does traxvoice_rnnoise's, from pyrnnoise at 48 kHz. |
| port | `uv run golden.py $D/models200.pkl $D/test-clean.npz $D/mimi_sparse_v1.bin ../../packages/traxvoice/test/golden/coder_vectors.json --method "Sparse 400 h raw + RNNoise, min 1"` | Exports the final tables (all 4 codebooks) and writes [coder_vectors.json](../../packages/traxvoice/test/golden/coder_vectors.json). |

`$L` is `$D/librispeech/LibriSpeech`. Mimi runs on the GPU when torch can get
one (about 900× real time on an RTX 5080: 100 h in 6.5 minutes);
`CUDA_VISIBLE_DEVICES=` forces the CPU (about 60× real time on 24 cores).
Keep your own recordings in `~/code/meshtrax/private/`, never here.

Run anything big in a memory-capped scope, as this PC's rule is:
`systemd-run --user --wait --collect --unit=<name> -p MemoryMax=14G -p MemorySwapMax=0 --setenv=PATH="$PATH" <command>`.
`encode.py --rnnoise` replaces its workers every 100 clips because pyrnnoise
leaks about 0.6 MB per clip at 24 kHz (see RESULTS.md, Dart port: memory).

## LiteRT (what the app runs)

| Command | What it does |
|---|---|
| `uv run litert_mimi.py encode <wav dir> <out.npz> --model <dir> --mode overlap` | Encodes with Kyutai's 2 s LiteRT graphs in overlapping windows and the quantizer in plain code, as the app will. |
| `uv run litert_mimi.py decode <tokens.npz> <out dir> --model <dir> --graph mimi_decoder_20s_fp16.tflite` | Decodes with our own 20 s decoder graph. |
| `uv run export_mimi.py <out dir> --part encoder --seconds 20 --fp16` (or `--part decoder`) | Exports Mimi's encoder or decoder from PyTorch to LiteRT (litert-torch) at a fixed length and checks the written file against PyTorch. |
| `uv run export_quantizer.py <out dir>` | Writes `mimi_rvq_4cb.bin`, Mimi's quantizer (first 4 codebooks), from PyTorch Mimi. |

Both are PEP 723 scripts with their own environments (LiteRT and litert-torch
need Python 3.11-3.12). The app's file set and its SHA-256s are in
`docs/technical/voice-plan.md`.

## Files

- `models.py`: static tables (order-0, and bucketed "previous frame" /
  "lower codebook" contexts), all quantized to integer frequencies summing to
  2^15, so estimates are what a real coder gets.
- `sparse.py`: the sparse context model with escape that the results recommend.
- `rangecoder.py`: the integer range coder (no floating point; every value
  below 2^40, so it ports to Dart on native and web).
- `encode.py`: audio to tokens, with optional noise mixing.
- `compare.py`, `build_tables.py`: training-set comparison and the final tables.
- `split.py`: cuts a long recording into voice notes at its pauses.
- `golden.py`: the table file format (in its docstring) and a decoder that
  reads only that file, as a port would.
