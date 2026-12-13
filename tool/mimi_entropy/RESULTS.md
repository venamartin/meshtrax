# Lossless entropy coding of Mimi tokens: results

Measured 2026-12-12 with `kyutai/mimi` (Transformers 5.27.1, PyTorch 2.15.0;
CPU for part 1, GPU for part 2). Mimi: 12.5 frames/s, 11-bit indices. One
packet body is 150 bytes (`DtpLayout.bodyBytes`). Parts 1-4 spend 1 byte of it
on the packet's frame count; the final format (see [Voice note
format](#voice-note-format)) adds a metadata byte, and the Answer counts both. 1 codebook is out of scope (too poor to use).

## Answer

**Through the app's sender chain (RNNoise, then pauses trimmed by RNNoise's
VAD) and with the final tables (400 h: clean and noisy speech, raw and through
RNNoise), at 2 codebooks one 150-byte packet holds 7.2-7.6 s of speech,
against 4.3 s uncoded (+65-76%).** Real range coder, final packet format
(metadata and frame count in every packet), every token checked:

| 2 codebooks | s/packet mean | 95% of packets hold ≥ | bits/frame (all bytes counted) | vs uncoded |
|---|---:|---:|---:|---:|
| Clean read speech | 7.63 | 6.72 | 12.70 | +76% |
| Speech + public-square noise (never trained on) | 7.53 | 6.56 | 12.85 | +74% |
| Speech + indoor café noise (never trained on) | 7.16 | 6.06 | 13.56 | +65% |
| Your outdoor walk (97 s, 7 notes) | | | | 26 → 13 packets, 1,439 bytes |

4 codebooks: 3.00-3.09 s per packet (95% hold at least 2.64-2.72 s), against
2.2 s uncoded.

Seconds here are seconds of sent (trimmed) speech; trimming also makes the
note shorter to send and to hear (your walk: 97 s → 72 s).

At 3 codebooks your walk takes 20 packets, at 4 codebooks 26 (uncoded: 37 and
48). A 5-packet note at 2 codebooks holds about 36-38 s of trimmed speech, a
15-packet note about 107-114 s.

What mattered, in order:
1. **Noise in the training set.** Tables from clean speech barely help on noisy
   speech (café: 4.7 s per packet, about what uncoded gives); with noise in
   training, 6.7 s (part 2).
2. **Sparse context tables** (part 1): the full previous index for codebook 1,
   codebook k-1 in the same frame for the rest, with an escape. They beat every
   bucketed table.
3. **Tables trained on what the chain sends**, RNNoise output as well as raw
   audio: +4-8% (part 4).

## Data

| Set | Use | Speech | Clips | Licence |
|---|---|---|---|---|
| LibriSpeech `dev-clean` | part 1 table building | 5.4 h | 2,703 | CC BY 4.0 |
| LibriSpeech `train-clean-100` | part 2 table building, clean and with noise mixed in | 100.6 h each | 28,539 | CC BY 4.0 |
| DEMAND `STRAFFIC`, `NFIELD`, `NPARK`, `SCAFE` (channel 1) | training noise: street traffic, field, park, city café terrace | 5 min each | | CC BY 4.0 |
| LibriSpeech `test-clean` | test (other speakers), clean | 5.4 h | 2,620 | CC BY 4.0 |
| `test-clean` + DEMAND `SPSQUARE` | test, public square (held out) | 5.4 h | 2,620 | CC BY 4.0 |
| `test-clean` + DEMAND `PCAFETER` | test, busy indoor cafeteria (held out) | 5.4 h | 2,620 | CC BY 4.0 |
| Your phone recordings | real noisy test: an 11 s clip, and 97 s walking outdoors, cut at your pauses into 7 notes | 108 s | 9 | yours; kept in `~/code/meshtrax/private/`, not in the repository |

Noise is mixed at a random SNR of 0-20 dB per clip (`encode.py --noise`,
seeded by file name). The test noises are environments the tables never saw.
Each LibriSpeech file is coded as one voice note (7.5 s on average), starting
from no context.

## Part 1: methods, on 5.4 h of clean speech

### Results (test-clean)

Bits/index are cross-entropy estimates from the same integer tables the coder
uses. Seconds per packet come from greedy packing into 1,192-bit bodies with
the "previous frame" context reset at every packet. They count only packets
that were filled, not each clip's short last one. "95% hold ≥" is the 5th
percentile: 95% of packets carry at least that much speech. Table size is
what the app would ship (16-bit frequencies, 3-byte sparse entries, 1-byte
bucket maps).

### 2 codebooks

| Method | cb1 | cb2 | bps | s/packet mean | s/packet, 95% hold ≥ | table size |
|---|---:|---:|---:|---:|---:|---:|
| Fixed 11 bits | 11.00 | 11.00 | 275 | 4.32 | 4.32 | 0 |
| Adaptive order-0, flat start | 11.14 | 10.75 | 274 | 4.30 | 4.08 | 0 |
| Order-0 | 10.06 | 9.97 | 250 | 4.69 | 4.48 | 8 KB |
| Prev, hash 64 | 8.44 | 9.81 | 228 | 5.13 | 4.80 | 520 KB |
| Prev, cluster 16 | 8.11 | 9.31 | 218 | 5.36 | 5.04 | 140 KB |
| Prev, cluster 64 | 7.53 | 9.59 | 214 | 5.45 | 5.04 | 524 KB |
| Prev, cluster 256 | 7.07 | 9.66 | 209 | 5.58 | 5.12 | 2.0 MB |
| Lower, cluster 64 | 7.53 | 8.52 | 201 | 5.81 | 5.36 | 520 KB |
| Prev 16 x lower 16 | 7.53 | 8.29 | 198 | 5.90 | 5.36 | 1.3 MB |
| Sparse, min count 3 | 6.22 | 8.82 | 188 | 6.20 | 5.52 | 132 KB |
| Sparse, min count 2 | 5.94 | 8.44 | 180 | 6.48 | 5.84 | 352 KB |
| **Sparse, order-0 parents** | **5.81** | **8.41** | **178** | **6.56** | **5.84** | **574 KB** |
| Sparse, min count 1 | 5.81 | 8.31 | 176 | 6.61 | 5.92 | 640 KB |
| Prev full 2048 (reference) | 5.82 | 9.46 | 191 | 6.11 | 5.60 | 16.0 MB |
| Learned GRU (reference, step 9) | 5.65 | 7.37 | 163 | ≈7.3 | | not for the app |

### 4 codebooks

| Method | cb1 | cb2 | cb3 | cb4 | bps | s/packet mean | s/packet, 95% hold ≥ | table size |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Fixed 11 bits | 11.00 | 11.00 | 11.00 | 11.00 | 550 | 2.16 | 2.16 | 0 |
| Adaptive order-0, flat start | 11.14 | 10.75 | 10.97 | 10.96 | 548 | 2.12 | 2.00 | 0 |
| Order-0 | 10.06 | 9.97 | 10.10 | 10.18 | 504 | 2.30 | 2.16 | 16 KB |
| Prev, hash 64 | 8.44 | 9.81 | 10.04 | 10.12 | 480 | 2.41 | 2.24 | 1.0 MB |
| Prev, cluster 16 | 8.11 | 9.31 | 9.92 | 10.03 | 467 | 2.47 | 2.32 | 280 KB |
| Prev, cluster 64 | 7.53 | 9.59 | 10.04 | 10.11 | 466 | 2.48 | 2.32 | 1.0 MB |
| Prev, cluster 256 | 7.07 | 9.66 | 10.02 | 10.08 | 460 | 2.51 | 2.32 | 4.0 MB |
| Lower, cluster 64 | 7.53 | 8.52 | 9.46 | 9.92 | 443 | 2.60 | 2.40 | 1.0 MB |
| Prev 16 x lower 16 | 7.53 | 8.29 | 9.18 | 9.72 | 434 | 2.66 | 2.40 | 3.5 MB |
| Sparse, min count 3 | 6.22 | 8.82 | 9.56 | 9.91 | 431 | 2.66 | 2.40 | 210 KB |
| Sparse, min count 2 | 5.94 | 8.44 | 9.49 | 9.90 | 422 | 2.72 | 2.48 | 656 KB |
| Sparse, order-0 parents | 5.81 | 8.41 | 9.52 | 10.11 | 423 | 2.71 | 2.48 | 1.5 MB |
| Sparse, min count 1 | 5.81 | 8.31 | 9.49 | 10.09 | 421 | 2.73 | 2.48 | 1.7 MB |
| Prev full 2048 (reference) | 5.82 | 9.46 | 9.94 | 10.02 | 440 | 2.62 | 2.40 | 32.0 MB |

At 4 codebooks entropy coding saves much less (550 → 421 bps, 2.2 → 2.7 s per
packet): codebooks 3 and 4 are close to random (9.5-10 bits).

### Methods

- **Order-0**: one frequency table per codebook.
- **Prev / Lower, hash or cluster B**: the context is the same codebook's
  previous index (Prev) or, for codebook 2 and up, codebook k-1's index in the
  same frame (Lower), grouped into B buckets by `index % B` (hash) or by
  clustering contexts with similar follower distributions (cluster). Each
  context's table is blended toward its parent, with the weight picked on held-out
  training speakers. In "Lower", codebook 1 uses "Prev, cluster 64".
- **Sparse**: the full 2,048-value context, but each context stores only the
  symbols seen after it in training (count ≥ min count) plus an escape count
  (PPM style). An unlisted symbol codes the escape, then itself with the parent.
  Codebook 1: context = its previous index. Codebook 2+: context = codebook k-1
  in this frame. Parents: "order-0 parents" uses plain order-0 for both. The
  others use "Prev, cluster 16" for codebook 2+ (and for codebook 1 at min
  count 2).
- **Adaptive order-0, flat start**: counts start at 1 in every clip. On
  7.5-second clips the coder never learns enough, so it's worse than fixed
  11-bit indices for codebook 1.

### Learned upper bound (step 9)

The GRU in [learned.py](learned.py) has 2 layers of 256 units. It reads past
frames and predicts codebook 1, then codebook 2 given codebook 1. It was trained
on the same 5.4 h on the CPU. Its best epoch (4 of 6) reached **13.01 bits per
frame**, against 14.23 for the recommended tables. I picked that epoch on the
test set, so the figure is a little optimistic, and it overfits after that. So
a learned model could save at most about **1.2 bits per frame (9%, about
0.6 s per packet)** over the tables. That isn't worth a float model in the
coding path, which would bring the photo model's burden: every phone must
compute it bit for bit alike, and that has to be proven per platform
(`docs/technical/photos.md` records it for LiteRT's float32 CPU path).

### Why sparse wins

Codebook 1 transitions are sparse: in 5.4 h only 65,592 of the 4.2 million
(prev, next) pairs occur, and pairs seen twice or more carry 84% of the mass.
Bucketing throws that structure away: 256 clusters still lose 1.25 bits
against the full table. A sparse list keeps it at 3 bytes per entry. Repeated
tokens are not the reason (only 6.6% of codebook 1 frames repeat the previous
index). Codebook 2 is best predicted from codebook 1 in the **same** frame
(8.3-8.4 bits), not from its own previous index (9.3+).

### Real coder (step 7) and packet independence (step 8)

The integer range coder ([rangecoder.py](rangecoder.py)) coded all 2,620
test clips into packets and back. **Every token came back identical (0
mismatched clips), for all three methods and both codebook counts, both
packetized and as one stream.**

| Method | cb | estimate bits/frame | real, packets | real, one stream | restart cost | s/packet mean (real) | 95% hold ≥ (real) | s/packet, one stream |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Sparse, order-0 parents | 2 | 14.23 | 14.45 | 14.27 | 1.3% | 6.56 | 5.84 | 6.73 |
| Sparse, min count 1 | 2 | 14.12 | 14.34 | 14.16 | 1.3% | 6.61 | 5.92 | 6.78 |
| Sparse, min count 2 | 2 | 14.39 | 14.61 | 14.43 | 1.3% | 6.48 | 5.84 | 6.65 |
| Sparse, order-0 parents | 4 | 33.86 | 34.35 | 33.90 | 1.3% | 2.71 | 2.48 | 2.83 |
| Sparse, min count 1 | 4 | 33.70 | 34.20 | 33.75 | 1.3% | 2.73 | 2.48 | 2.84 |

"Real, packets" counts every body byte, including the frame-count byte and
each clip's short last packet. The coder's own overhead is small, because its
flush sends only the bytes needed to pin the final value: trailing zero bytes
are dropped and the decoder reads zeros past the end. Restarting the coder and
context at every packet, so that one lost packet doesn't spoil the next,
costs **1.3%** (about 0.17 s per packet). That's worth paying.

### Noisy speech (one phone recording)

One 11-second m4a recording from your phone (AAC, 48 kHz mono), 138 frames,
coded with the tables built on clean dev-clean. Frame loudness ranges from
−56 to −15 dB.

| Method | cb1 | cb2 | cb3 | cb4 | 2 cb bits/frame | 2 cb s/packet | 4 cb s/packet |
|---|---:|---:|---:|---:|---:|---:|---:|
| Fixed 11 bits | 11.00 | 11.00 | 11.00 | 11.00 | 22.00 | 4.32 | 2.16 |
| Adaptive order-0, flat start | 10.60 | 11.21 | | | 21.81 | 4.37 | |
| Order-0 | 10.54 | 10.46 | 11.02 | 10.82 | 21.01 | 4.54 | 2.23 |
| Prev, cluster 16 | 8.60 | 10.08 | 11.02 | 10.70 | 18.68 | 5.11 | 2.36 |
| Lower, cluster 64 | 7.97 | 9.68 | 10.85 | 10.68 | 17.64 | 5.40 | 2.43 |
| Sparse, min count 2 | 6.17 | 10.06 | 11.19 | 10.88 | 16.23 | 5.88 | 2.49 |
| **Sparse, order-0 parents** | **6.11** | **9.85** | 11.17 | 11.25 | **15.96** | **5.97** | 2.48 |
| Sparse, min count 1 | 6.11 | 9.76 | 11.20 | 11.19 | 15.87 | 6.01 | 2.49 |

Seconds per packet here are 1,192 bits ÷ (bits per frame × 12.5); one clip is
too short for packet percentiles.

**Real coder:** the clip went into 2 packets at 2 codebooks (75 frames = 6.0 s
in a full 150-byte packet, then 63 frames in 129 bytes). It went into 5 packets
at 4 codebooks. All tokens came back identical. The restart cost is again about
1% (16.17 bits per frame in packets, 16.00 as one stream).

**What noise does:**
- **Codebook 1** barely changes (6.11 against 5.81 bits on clean): the
  transitions of the coarse codebook hold up.
- **Codebook 2** loses the most (9.85 against 8.41). Its link to codebook 1 is
  weaker in noise, or different from read speech.
- **Codebooks 3 and 4** code *worse* than fixed 11 bits (11.2): their
  clean-speech tables don't fit. A coder should fall back to fixed or order-0
  for a codebook when the tables don't help, or train on noisy speech.
- **Quiet frames are cheap**: the 16 frames below the VAD threshold cost 11.4
  bits per frame at 2 codebooks, against 16.6 for the speech frames.
- **Silence trimming** removed 6 frames (4%). The recording starts and ends
  close to the speech.

### Silence (step 6)

An energy VAD (frames above max(peak − 35 dB, −55 dBFS), one frame of margin)
trims **5.0%** of frames from the ends of test-clean clips. LibriSpeech is
already cut at sentence boundaries, so this understates a press-to-talk voice
note with its lead-in and tail. Measure it again on your own recordings.

## Part 2: more speech, and noise

Same method ("Sparse, order-0 parents", see part 1), with tables built from
different training sets. Estimates at 2 codebooks, in bits per frame, with
seconds per packet in brackets. [compare.py](compare.py) makes the table.

| Tables | Min count | Size, 2 cb | Clean | Public square | Café | Your recordings |
|---|---:|---:|---:|---:|---:|---:|
| Uncoded | | 0 | 22.00 (4.33) | 22.00 (4.33) | 22.00 (4.33) | 22.00 (4.33) |
| 5.4 h clean (part 1) | 1 | 574 KB | 14.23 (6.56) | 16.95 (5.54) | 19.89 (4.71) | 17.08 (5.58) |
| 100 h clean | 1 | 2.4 MB | 12.62 (7.41) | 15.13 (6.18) | 18.69 (4.97) | 15.42 (6.18) |
| 100 h clean | 5 | 792 KB | 12.98 (7.20) | 15.76 (5.94) | 19.06 (4.89) | 16.45 (5.80) |
| 100 h noisy | 1 | 2.9 MB | 15.00 (6.31) | 13.29 (7.05) | 13.69 (6.83) | 14.28 (6.68) |
| **200 h clean + noisy** | **1** | **3.4 MB** | **12.76 (7.34)** | **13.31 (7.04)** | **13.95 (6.70)** | **13.97 (6.83)** |
| 200 h clean + noisy | 5 | 1.3 MB | 12.97 (7.21) | 13.56 (6.90) | 14.34 (6.51) | 14.68 (6.50) |
| 200 h clean + noisy | 8 | 968 KB | 13.12 (7.13) | 13.73 (6.81) | 14.56 (6.41) | 14.90 (6.40) |
| 200 h clean + noisy | 20 | 462 KB | 13.61 (6.87) | 14.22 (6.57) | 15.14 (6.16) | 15.39 (6.19) |

Your recordings are too few for packed averages, so their seconds are 1,192 bits
÷ (bits per frame × 12.5).

**What it shows:**
- **More clean speech** (5.4 → 100 h) saves 1.6 bits per frame on clean speech,
  more than the trend from part 1 predicted. On noisy speech it helps much less.
- **Noise in training** is what makes noisy speech pay. Codebooks 2-4 are the
  ones it fixes: on café noise they take 11.6 / 11.6 / 11.3 bits with the 5.4 h
  clean tables, and 8.2 / 9.7 / 10.3 with clean + noisy (min 5). Before, codebooks 3-4 coded worse than fixed
  11 bits on noisy speech.
- **Clean and noisy together** lose almost nothing on clean speech (12.76 against
  12.62 bits) and are best or close to best on everything else. One set of
  tables covers both.
- **Min count 1** (keep every pair seen) is worth 3-6% over pruned tables; the
  tables can be large because they're downloaded with the Mimi model.

**3 and 4 codebooks** (200 h clean + noisy, min 1; seconds per packet):

| | Clean | Public square | Café | Your recordings | Uncoded |
|---|---:|---:|---:|---:|---:|
| 3 codebooks | 4.29 | 4.17 | 3.97 | 3.98 | 2.89 |
| 4 codebooks | 2.94 | 2.88 | 2.75 | 2.76 | 2.17 |

### Real coder, part 2 tables

All 7,860 test clips (clean, public square, café) coded into packets and back
with the 200 h, min 1 tables: **0 mismatched clips**, at 2 and 4 codebooks,
packetized and as one stream. Restarting the coder per packet costs 1.3%, as in
part 1.

| | cb | bits/frame, packets | bits/frame, one stream | s/packet mean | 95% hold ≥ |
|---|---:|---:|---:|---:|---:|
| Clean | 2 | 12.97 | 12.80 | 7.34 | 6.64 |
| Public square | 2 | 13.53 | 13.35 | 7.04 | 6.08 |
| Café | 2 | 14.18 | 14.00 | 6.70 | 5.76 |
| Clean | 4 | 31.83 | 31.40 | 2.94 | 2.64 |
| Public square | 4 | 32.66 | 32.23 | 2.88 | 2.64 |
| Café | 4 | 34.22 | 33.77 | 2.75 | 2.48 |

### Your recordings, packet by packet

The 97 s outdoor recording was cut at its pauses (`split.py`, measured from the
noise floor) into 7 voice notes. Packets per note, real coder, every token
checked:

| Note | Length | 2 cb: uncoded | first tables | final tables | 3 cb: uncoded | final | 4 cb: uncoded | final |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 18.6 s | 5 | 4 | **3** | 7 | 5 | 9 | 7 |
| 2 | 12.6 s | 3 | 3 | **2** | 5 | 4 | 6 | 5 |
| 3 | 12.6 s | 3 | 3 | **2** | 5 | 3 | 6 | 5 |
| 4 | 10.6 s | 3 | 2 | **2** | 4 | 3 | 5 | 4 |
| 5 | 4.7 s | 2 | 1 | **1** | 2 | 2 | 3 | 2 |
| 6 | 21.9 s | 6 | 4 | **4** | 8 | 6 | 11 | 9 |
| 7 | 16.2 s | 4 | 3 | **3** | 6 | 5 | 8 | 6 |
| **All 7** | 97 s | **26** | **20** | **17** | **37** | **28** | **48** | **38** |
| As one note | 97 s | 23 | 18 | 15 | 34 | 24 | 45 | 35 |
| Earlier 11 s clip | 11.0 s | 3 | 2 | 2 | 4 | 3 | 6 | 5 |

At 2 codebooks the final tables take the walk from 26 packets to 17 (-35%).

## Voice note length at the packet limits

Your limits: **regular mesh 5 data packets** (plus the repair packet), **Trax
mode 15**. Seconds of speech that fit, part 2 tables on raw audio, real coder
(through the final chain and tables, add about 4-8%; see the Answer). LibriSpeech
figures are from 124 notes of 160 s (test-clean chapters joined), coded until
the limit. "95% get ≥" is the 5th percentile.

| Codebooks | Audio | 5 packets: mean | 95% get ≥ | lowest | 15 packets: mean | 95% get ≥ | lowest |
|---:|---|---:|---:|---:|---:|---:|---:|
| 2 | Uncoded | 21.6 s | 21.6 | 21.6 | 64.8 s | 64.8 | 64.8 |
| 2 | Clean | **37.1 s** | 34.3 | 33.1 | **111 s** | 104 | 98 |
| 2 | Café (never trained on) | **33.9 s** | 31.3 | 28.3 | **102 s** | 94 | 87 |
| 2 | Your walk | 35.0 s | | | 97 s (all of it, in exactly 15) | | |
| 3 | Clean | 21.8 s | 20.1 | 19.4 | 65 s | 61 | 59 |
| 3 | Café | 20.1 s | 18.4 | 17.5 | 60 s | 57 | 54 |
| 3 | Your walk | 20.9 s | | | 62 s | | |
| 4 | Clean | 15.0 s | 13.9 | 13.2 | 45 s | 42 | 40 |
| 4 | Café | 13.9 s | 12.8 | 12.5 | 42 s | 39 | 39 |
| 4 | Your walk | 13.9 s | | | 43 s | | |

Uncoded, 3 codebooks give 14.4 s in 5 packets (43 s in 15); 4 codebooks give
10.8 s (32 s).

**Coded length varies with the audio**, so a fixed time limit has to be the
worst case (about 28 s for 5 packets at 2 codebooks in café noise). Better: the
recorder codes as it goes (Mimi streams) and stops when the packets are full,
showing the time left. Then each note gets all the speech its packets hold.

Your 7 walk notes all fit the 5-packet limit at 2 codebooks (the longest, 21.9
s, takes 4). At 3 codebooks note 6 needs 6 packets, and at 4 codebooks four of
the seven exceed 5.

## Part 3: noise filter and pause trimming before Mimi (sender side)

Both run on the sending phone before Mimi, so receivers need nothing new and
nothing has to match bit for bit. Measured with the final tables.

### Noise filters

Filters ([denoise.py](denoise.py)): `hpf` (100 Hz high-pass), `nr`
(noisereduce spectral gating), `rnnoise` (RNNoise), `df` (DeepFilterNet 3,
full), `df24` and `df12` (DeepFilterNet limited to 24 or 12 dB of
suppression), `hpf+df`, `norm` (loudness to -16 dBFS) and `df+norm`. Test
sets: 1-hour subsets (every 5th test-clean file), clean, with public-square
noise and with café noise. 2 codebooks, seconds per packet:

| Filter | Clean | Public square | Café | Your walk: packets (bytes) |
|---|---:|---:|---:|---:|
| none | 7.46 | 7.16 | 6.81 | 17 (2,150) |
| hpf | 7.43 | 7.19 | 6.85 | 17 (2,144) |
| nr | 7.26 | 7.00 | 6.57 | 17 (1,965) |
| **rnnoise** | **7.78** | **7.47** | 6.91 | **13 (1,648)** |
| df | 7.56 | 7.44 | 7.02 | 15 (1,721) |
| df24 | 7.55 | 7.38 | 6.95 | 16 (1,912) |
| df12 | 7.51 | 7.35 | 7.03 | 17 (1,952) |
| hpf+df | 7.59 | 7.50 | 6.96 | 15 (1,774) |
| norm | 7.30 | 7.01 | 6.64 | 17 (2,170) |

- **With noise-trained tables, filtering adds 3-5% on the test sets.** With
  clean-only tables DeepFilterNet would take café speech from 5.1 to 7.1 s per
  packet: a filter and noisy training tables largely do the same job.
- **On your real walk it saves 20-23%**, mostly in the pauses. Unfiltered, a
  pause frame costs 12.2 bits (Mimi codes the wind and traffic); RNNoise gates
  pauses to silence (4.8 bits), DeepFilterNet nearly so (5.8). Inside speech
  both save 4-5%. LibriSpeech is 18% pause and your walk 37%, which is why the
  ranking differs between them; in café babble DeepFilterNet does better.
- noisereduce and normalizing make it worse; the high-pass does nothing.
- **Your choice: RNNoise**, by ear ("good enough"; some of the others "make a
  mess of the audio"). One filter, behind a setting that is on by default.
  RNNoise is about 100 KB, BSD-licensed, and runs far faster than real time on
  a phone.

### Pause trimming

Removing the quiet at the start and end of a note entirely, and capping each
pause inside at a set length (half kept at each side, 10 ms crossfade). This
first test found pauses by loudness against the noise floor; the final chain
finds them with RNNoise's VAD instead (part 4). Your walk's 7 notes, the
part 2 tables:

| Version | Length | 2 cb packets (bytes) | 4 cb packets (bytes) |
|---|---:|---:|---:|
| as recorded | 97.2 s | 17 (2,150) | 38 (5,136) |
| RNNoise | 97.2 s | 13 (1,648) | 29 (3,828) |
| RNNoise + ends trimmed | 83.8 s | 13 (1,550) | 29 (3,646) |
| RNNoise + ends + pauses ≤ 0.6 s | 79.9 s | 13 (1,538) | 29 (3,603) |
| RNNoise + ends + pauses ≤ 0.4 s | 76.8 s | 13 (1,506) | 28 (3,541) |
| RNNoise + ends + pauses ≤ 0.25 s | 72.9 s | 13 (1,502) | 27 (3,500) |
| no filter + ends + pauses ≤ 0.4 s | 76.8 s | 15 (1,785) | 32 (4,265) |

- **Once RNNoise is on, trimming pauses saves bytes (6-9%) but rarely a
  packet**: RNNoise has already made the pauses nearly free. Without a filter
  it matters more (2,150 → 1,785 bytes at 0.4 s).
- **The real gain is listening time**: the walk plays in 77 s instead of 97 s.
  Trimming the ends alone takes 1.6 s off your 11 s clip.
- Your walk's pauses were deliberately long; everyday notes have shorter ones,
  so expect less.

## Part 4: pauses by RNNoise's VAD, and tables for the sender chain

**Pauses by VAD.** [pauses.py](pauses.py) now finds pauses with RNNoise's own
speech probability (every 10 ms): speech where it is at least 0.5, widened by
100 ms each side to keep word onsets and endings; the rest is pause. No second
model: RNNoise already runs. It cuts the denoised audio directly (its output
lags the input by 20 ms; with the filter switched off the cuts shift to match).
On your walk it trims more than the loudness rule did (97 s → 72 s), because
noise no longer hides the pauses.

**Tables.** Two new table sets, from train-clean-100 through the chain
(`encode.py --rnnoise --trim 0.4`, clean and with the training noise): one
from that alone (200 h), one with the raw 200 h as well (400 h). 2 codebooks,
seconds per packet (estimates, 1-hour test subsets):

| Test audio | Raw tables (200 h, part 2) | RNNoise-only (200 h) | **Raw + RNNoise (400 h)** |
|---|---:|---:|---:|
| Clean, through the chain | 7.39 | 7.76 | **7.71** |
| Public square, through the chain | 7.23 | 7.70 | **7.62** |
| Café, through the chain | 6.70 | 7.30 | **7.22** |
| Your walk, through the chain | 7.11 | 7.61 | **7.59** |
| Clean, filter off | 7.46 | 6.62 | **7.53** |
| Public square, filter off | 7.16 | 5.54 | **7.08** |
| Café, filter off | 6.81 | 4.90 | **6.66** |
| Your walk, filter off | 6.83 | 4.96 | **6.85** |

- Tables trained on the chain's output give 4-8% more speech per packet on
  chain audio.
- RNNoise-only tables collapse when the filter is switched off (café 4.9 s);
  the filter is a setting, so they're out.
- **Raw + RNNoise tables lose under 1% to either specialist on its own audio**:
  one set covers both settings. 3 and 4 codebooks show the same pattern (4
  codebooks through the chain: 3.07-3.23 s per packet).

Real coder on the chain test sets with the 400 h tables: 0 mismatched clips of
1,572, at 2 and 4 codebooks (numbers in the Answer). Your walk, through the
chain, packets (bytes) per note:

| Note | Length (trimmed) | 2 codebooks | 3 codebooks | 4 codebooks |
|---|---:|---:|---:|---:|
| 1 | 18.6 → 11.9 s | 2 (257) | 3 (426) | 5 (604) |
| 2 | 12.6 → 11.4 s | 2 (230) | 3 (390) | 4 (554) |
| 3 | 12.6 → 9.0 s | 2 (189) | 3 (312) | 3 (439) |
| 4 | 10.6 → 6.0 s | 1 (123) | 2 (196) | 2 (267) |
| 5 | 4.7 → 3.2 s | 1 (76) | 1 (121) | 2 (169) |
| 6 | 21.9 → 18.5 s | 3 (372) | 5 (616) | 6 (873) |
| 7 | 16.2 → 11.6 s | 2 (192) | 3 (329) | 4 (474) |
| **Total** | **97 → 72 s** | **13 (1,439)** | **20 (2,390)** | **26 (3,380)** |

(Final format, metadata byte included; every packet also decoded on its own.)

As recorded, with the part 2 tables: 17 packets (2,150 bytes) at 2 codebooks,
38 at 4. Uncoded: 26 and 48.

## Voice note format

Voice notes go out as traxdtp transfers like photos and Trex
(`DtpLayout(MeshTraxKind.voice)`, kind 6): traxdtp's header, reassembler,
retries, XOR repair packet and asking for lost packets (`DtpRequest`,
`rules.dart`) as they are. The limit is 5 data packets + repair on the regular
mesh and 15 in Trax mode. What is voice's own is each packet's body:

```
  off  size  field
  0    1     metadata: table id (bits 0-3) | codebooks - 2 (bits 4-5) | 0 (bits 6-7)
  1    1     frames in this packet
  2    ..    range-coded tokens (rangecoder.py), the coder restarted in this packet
```

- **Every packet carries the metadata and restarts the coder, so every packet
  plays on its own.** If packets 2-4 arrive and packet 1 and the repair don't,
  2-4 still play, with a gap where packet 1's seconds were. Photos keep their
  metadata in packet 0 only, but a photo needs every packet; a voice note
  doesn't. The cost: one byte a packet, about 0.7%.
- **Table id**: which tables coded the note. 0 is uncoded (plain 11-bit
  indices, which every version can play); 1 is the 400 h tables here. A new
  table file (other training data, more data, LiteRT tokens) takes the next id;
  ids are never reused and files never overwritten. The app keeps a list of
  table id → SHA-256 and downloads the files with the Mimi model, checked like
  the photo models; it keeps every table it has used, so old notes still play.
  A phone that doesn't know a note's table id says "needs a newer MeshTrax".
- **Codebooks**: 2, 3 or 4 (one value spare).
- **Bits 6-7** are zero; a reader refuses a packet with them set.
- **A new format** (a different Mimi model or coder, or a changed body) is a new
  version in traxdtp's version nibble instead, which older phones ignore, as
  traxdtp already does.
- **Rolling out a new table id** takes two releases: release N can decode it,
  release N+1 sends it. In DMs a phone can use it once it has received a note
  with that id from the contact.
- **Each table id's build is written down** in the repository (training data,
  noise, chain settings, min count, SHA-256), so it can be rebuilt exactly
  with `build_tables.py` and `golden.py`.

## Recommendation

**Sender pipeline:** microphone (48 kHz) → RNNoise (a setting, on by default)
→ pauses found by RNNoise's VAD: removed at the start and end, capped at 0.4 s
inside (your pick by ear) → 24 kHz → Mimi → range coder → traxdtp packets. The
receiver only decodes.

Use **sparse context tables built from 400 h: train-clean-100 clean and with
noise, each raw and through the chain; min count 1**, at 2 codebooks (3 or 4
work the same way with the same file):

- **Gain at 2 codebooks**: 7.2-7.6 s of trimmed speech per packet against 4.3 s;
  your walk in half the packets (26 → 13).
- **Format**: as in [Voice note format](#voice-note-format); these tables are
  table id 1.
- **Tables**: one file for all 4 codebooks, `mimi_sparse_v1.bin`, 23.6 MB
  (13.5 MB gzipped; sha256 `02cdcd5caccef920…0ac15d84624a`). 2 codebooks need
  only the first two codebooks' tables: 6.0 MB in this file (4.5 MB if entries
  were packed in 3 bytes). Download it **with the Mimi model**, pinned by SHA-256
  as the photo models are (`docs/technical/photos.md`), never overwritten: a
  better table is a new file with a new pin.
- **Versioning**: sender and receiver must have the identical file. Each voice
  note names its table (a few bits; one value meaning "uncoded, 11-bit
  indices", which every version can play). A new table rolls out in two app
  releases: the first can decode it, the next sends it. A phone without the
  table says "needs a newer MeshTrax", as photos do.
- **Dart port: straightforward.** The range coder is about 80 lines of integer
  code: shifts, one division per symbol, all values below 2^40, so it also
  works on the web. Per codebook the file holds a 2,048-entry order-0 table,
  2,048 escape counts and the sparse lists. Decoding a symbol searches one
  context's list or the cumulative order-0 table, 25-50 times a second.
  Nothing floating-point is in the coding path: the tables are integers made
  offline, so there's no cross-device bit-exactness to prove.
- **Golden vectors**: [coder_vectors.json](../../packages/traxvoice/test/golden/coder_vectors.json) has
  self-contained range-coder cases (small tables, symbols in, bytes out) and
  model cases at 2 and 4 codebooks (frames in, packet bodies out, final
  format): three test clips (shortest, about 60 frames, longest) plus one
  frame, a held token, random tokens that take the escape path, and one packet
  decoded alone, the others missing. A decoder that reads only the table
  file decodes them all back. The vectors need that exact file (by SHA-256);
  rebuild both together.

### Dart port: memory

The Python tools hit a leak in pyrnnoise: about 0.6 MB per clip, enough over
28,000 clips to need recycled worker processes. Measured over 200 clips of 12 s:
RNNoise's C library (create, run, destroy) and the wrapper at 48 kHz stay flat;
the wrapper at 24 kHz grows, because it resamples through FFmpeg filter graphs
it never frees. So for the app:

1. **Run RNNoise at 48 kHz**, its own rate: record at 48 kHz, denoise, then halve
   to 24 kHz for Mimi with a small low-pass filter and every second sample. No
   resampler library.
2. **One RNNoise state per recording**: `rnnoise_create` at the start,
   `rnnoise_destroy` in a `finally` (cancel and errors too), with a
   `NativeFinalizer` as the safety net.
3. **No allocation per 10 ms frame**: the native input and output buffers are
   allocated once per recording and reused, 100 frames a second.
4. **Mimi's LiteRT interpreter** loads once, is reused for every note and is
   closed when the voice feature goes away.
5. **The range coder and tables are plain Dart objects**, loaded once and shared.
6. **A leak test**: encode and decode a few hundred notes in a loop and check
   that `ProcessInfo.currentRss` (native memory included) stops growing; run it on
   a phone as well as the desktop.

### Possible next steps

- **Richer contexts.** With size no longer a limit, codebook 2+ could use two
  indices (codebook k-1 this frame **and** its own previous index) as a sparse
  context, and more training speech (`train-clean-360`, `train-other-500`).
  The learned model in part 1 suggests roughly 1 bit per frame may be left.
- **More of your own recordings**, for a real noisy figure beyond 108 s:
  wind, driving, a vehicle cab.
- **Tables from LiteRT tokens.** These tables were built from PyTorch tokens.
  The app's LiteRT Mimi may differ by about 1% of tokens (as GPU and CPU do
  here), which changes the statistics slightly but never correctness.

## Files outside the repository

- Data, tokens, fitted models and the table file:
  `~/code/claude-repos/mimi-entropy-data/` (9.9 GB: LibriSpeech, DEMAND
  noise and tokens).
- Listening files: `~/code/claude-repos/mimi-entropy-data/listen/` (5
  test-clean clips at 2 and 4 codebooks, and one traffic mix).
- Your recordings, their chunks and decodes (2, 3 and 4 codebooks):
  `~/code/meshtrax/private/voice-2026-12-12/` (git-ignored).
