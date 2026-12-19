# Voice notes: plan

Status: **being built** on `feat/voice-notes`, stages 0-5 done (see "Order of
work"). The research behind it is in `tool/mimi_entropy/RESULTS.md`
(2026-12-12).

A voice note is speech recorded on the phone, coded with Kyutai's Mimi at 2, 3
or 4 codebooks, entropy coded with tables made offline, and sent over traxdtp
like a photo or a Trex. At 2 codebooks one 150-byte packet holds about 7.2-7.6 s
of speech; a 5-packet note about 36-38 s, a 15-packet note about 107-114 s.

## Decided

- **Its own package, `packages/traxvoice`**, like `traxpix` and `traxtrex`.
- **Transfers through `packages/traxdtp`** as they are: `DtpLayout`, the
  reassembler, retries, the XOR repair packet, asking for lost packets
  (`DtpRequest`, `rules.dart`), and the app's `lib/services/dtp_mesh.dart` and
  `dtp_kept.dart`. Nothing about transfers is copied.
- **Receiving looks like photos and Trex**: the receiving strip above the
  composer, the card in the chat bubble, the incomplete line, the same `DtpAsk`.
- **Packet limit**: 5 data packets + the repair packet where
  `photoRulesApply(freq)` (MeshCore's preset frequencies), 15 + repair on the
  off-grid / TRAX frequencies.
- **Platforms**: Android, iOS and macOS record and play (the app's LiteRT
  platforms). Linux and Windows receive voice notes and show them (sender,
  length, packets) with "Play on your phone"; LiteRT for the desktops later.
- **One PR**, built in stages on one branch, opened when it works end to end on
  phones.
- **Codebooks**: 2, 3 or 4 (never 1); 4 by default. A note too long for its
  packets drops to fewer so it fits (owner, 2026-12-16).
- **Sender chain**: microphone at 48 kHz → RNNoise (a setting, on by default) →
  pauses found by RNNoise's VAD: removed at the start and end, capped at 0.4 s
  inside → 24 kHz → Mimi → range coder → packets. The receiver only decodes.
- **Packet body** (every packet; any packet plays on its own):
  `[metadata: table id bits 0-3, codebooks-2 bits 4-5][frames][coded tokens]`.
  Table id 0 = uncoded, 1 = the 400 h tables.
- **Model files are hosted by TRAXMAPMAKER** on Cloudflare next to the photo
  models, pinned by SHA-256, never overwritten.
- **No memory leaks** (RESULTS.md, "Dart port: memory").
- **Models are loaded only while in use, and unloaded straight after. Memory
  is critical.** Encoder and decoder each peak at about 1.3 GB while running
  a 20 s window. The encoder (78.7 MB file) is loaded for each window run and
  freed straight after (about 0.15 s to load on a Galaxy S20), so a recording
  holds only its audio between runs; the decoder (81.5 MB) is loaded to decode
  a note and disposed as soon as its audio is made: nothing stays resident
  between notes, and the encoder and decoder are never loaded at the same
  time. Before loading, check free memory as the photo code does
  (`image_codec_memory.dart`); every `LiteRtModel` and the RNNoise state is
  disposed in a `finally`, also on cancel and errors. The phone test showed the
  memory coming back (1.28 GB → 427 MB in a debug build) once the models were
  disposed.

## Pieces

### 1. `packages/traxvoice` (pure Dart, all platforms)

(Linux and Windows use it to read packets and show notes, even without Mimi.)

- `range_coder.dart`: the integer range coder from `tool/mimi_entropy/rangecoder.py`
  (values below 2^40, so the web works too).
- `voice_tables.dart`: reads `mimi_sparse_v1.bin` (format in `golden.py`).
- `voice_packets.dart`: `voiceLayout = DtpLayout(MeshTraxKind.voice)`; frames
  ↔ packet bodies with the metadata byte; greedy packing to 150 bytes; decode
  one packet alone.
- `voice_chain.dart`: the pause trimming (VAD spans, ends removed, 0.4 s cap,
  10 ms crossfade) and 48 → 24 kHz halving, given RNNoise's output and
  probabilities.
- Tests: `test/golden/coder_vectors.json` (range coder and model cases, one packet
  alone), trimming cases, and a leak test (encode and decode a few hundred
  notes; `ProcessInfo.currentRss` must stop growing).

### 2. `packages/traxvoice_native` (or inside traxvoice): RNNoise

- RNNoise's C sources (BSD-3) built by a Dart native-assets hook with
  `native_toolchain_c`, the way `tools/flserial_patched/hook/build.dart` does,
  for Android, iOS, macOS, Linux and Windows.
- `dart:ffi`: one state per recording, `rnnoise_destroy` in a `finally` and a
  `NativeFinalizer`, buffers allocated once per recording, 48 kHz in.

### 3. Mimi on LiteRT

- **Both halves are our own export** of `kyutai/mimi` (CC-BY-4.0) through
  Hugging Face Transformers (`tool/mimi_entropy/export_mimi.py`, litert-torch
  0.11.1), fixed at 20 s, fp16 weights, run the same way: a note up to 20 s in
  one run, a longer one in 20 s windows each starting 4 s before the previous
  one ends. The owner's call: having the two sides differ was a risk.
- **Encoder**: `mimi_encoder_20s_fp16.tflite`, audio to the quantizer's input.
  Kyutai's 2 s encoder graphs cost no extra bits, but their tokens drift from
  Mimi's own (only 54% of codebook 4 equal to whole-note encoding); 20 s
  windows with 4 s context keep 93-99% equal (see "Encoder windows").
- **Quantizer**: done in Dart from `mimi_rvq_4cb.bin` (`export_quantizer.py`,
  from PyTorch Mimi: byte for byte Kyutai's `mimi_rvq.bin` cut to the 4
  codebooks we use): nearest codebook entry, residual loop; and
  the reverse (sum the entries, project) before decoding.
- **Decoder: our own export** (`tool/mimi_entropy/export_mimi.py --part decoder`,
  litert-torch 0.11.1 from PyTorch Mimi): one graph for 20 s, fp16 weights.
  A note up to 20 s decodes in one run; a longer one in 20 s windows, each
  starting 4 s before the previous one ends. Kyutai's 2 s decoder graphs clicked
  and sounded strange at the joins (listening test), because Mimi's decoder needs
  12-20 s of history; ours matches a whole-clip PyTorch decode.
- **The LiteRT binding is shared, not copied**: move `litert_api.dart` out of
  `traxpix_litert` into a small shared package both use, or have
  `traxvoice_litert` depend on `traxpix_litert` for it.
- Today's binding is CPU-only and Android/iOS/macOS only. The card puts Mimi's
  convolution graphs on the GPU (CPU decode on a Pixel 8a: about 0.94 s per 2 s
  graph run). Adding the GPU accelerator to the binding is likely needed.
- While recording, the encoder runs a window after the first 20 s and then
  every 16 s; at the end it runs the last one, padded (about 2.5 s on a
  Galaxy S20 before a note under 20 s can go).

### 4. App: recording, playback, sending (`lib/services/voice_*.dart`)

- **Packages**: `record` (microphone, 48 kHz PCM stream) and `just_audio`
  (playback). Permissions: `RECORD_AUDIO` (Android),
  `NSMicrophoneUsageDescription` (iOS, macOS).
- **The phone's audio** (`VoiceAudioSession`, through `audio_session`): a
  note takes it as it starts and gives it back when it ends, is stopped,
  fails (just_audio goes idle) or its headphones go; going straight on to
  another note keeps it. On Android it asks for transient focus
  (`gainTransient`), so music pauses and plays on after the note; permanent
  focus told music apps to stop for good, and a call had to take the focus
  from MeshTrax. After a call took it, the next note asks again rather than
  playing over the call. On iOS a note plays as spoken audio, and giving it
  back tells other apps to resume. Every take gives the phone's audio back
  once the microphone has stopped, or when the take doesn't start, which also
  deactivates the session `record` leaves active on iOS; one that starts as a
  note plays keeps the note's hold until then, so paused music doesn't come
  back into the microphone. A take waits for any release still under way, so
  one can't land on the microphone. Still open:
  on Android `record` takes permanent focus for a take, so music a recording
  stopped doesn't resume. Owner, 2026-12-13: release the phone's resources
  after playing or recording.
- **Recorder**: hold-to-talk or tap-to-start in the composer. It codes as it
  goes and **stops when the packets are full** (5 or 15), showing the time left,
  so each note holds all the speech its packets can carry. A frame's first
  codebooks are the codes of a note coded with fewer (the quantizer is
  residual), so `VoiceChain` packs the frames at every level from the chosen
  codebooks down to 2 as they come; the note keeps the most codebooks that
  still hold all of it, and stops once 2 are full. The time left is what 2
  still hold.
- **`VoiceMesh`** on `DtpChat`, the chat side `TrexMesh` had, moved out so
  both use one copy: `DtpMesh` with `voiceLayout`,
  `ChannelRequestKind.voicePackets` (3), the photo rules and waits, `DtpKept`
  file `voice_packets.json`, sweep every 5 s, send via `ingestPhotoMessage`
  (`'voice:…'` packet hash) then `dtp.send`.
- **The 5/15 limit**: 5 where `photoRulesApply(freq)` (MeshCore's preset
  frequencies), 15 on the off-grid / TRAX frequencies: `VoiceMesh.maxPackets`.
- **Store**: `VoiceStore` keeps each note's packet bodies by messageId (like
  `TrexShareStore`), so a note is re-decoded on play, not stored as audio.

### 5. App: receiving (looks like photos and Trex)

- `VoiceReceivingStrip`: the progress ring with a microphone icon, sender in
  bold, "{id} · got of total packets", lost packets in red, `DtpAsk`.
- **The sender's name**: a voice note carries none, so it is named as a
  photo that carried none (`SenderNames`, docs/technical/photos.md): a chat
  node with the sender's key prefix, else a name a photo or Trex from that
  prefix carried, else "Node beef". Its row takes the name once one is
  known, and a sender blocked under a stand-in stays blocked.
- `VoiceMessageCard` in the chat bubble: play/pause, length, a simple level
  bar, the sender's "Packet 2 of 4" line and "Send again" as photos and Trex
  have; "Get voice notes" when the model isn't installed (like "Get photos").
- **Incomplete notes still play**: every packet decodes on its own, so a note
  missing packets plays what came, with silence where the lost packets were,
  and says "x of y packets" with Ask for the rest.
- Settings: voice notes on/off, the noise filter (on by default), codebooks
  (4 by default), the model download with progress, as in
  `photo_settings_section.dart`.

### 6. Model hosting (TRAXMAPMAKER)

`https://maps.meshtrax.io/models/voice/v1-litert/<sha256>/<name>`, next to
`models/ft8/v1-litert`, downloaded through the map downloader with SHA-256
checks, like `PhotoModelDownloads`. 209.0 MB in all (`kVoiceModelFiles`):

| File | Bytes | SHA-256 | From |
|---|---:|---|---|
| `mimi_encoder_20s_fp16.tflite` | 78,688,272 | `38c2dd6542e90a999167ec197adc1ab620b9e2124b62774b9f7b25d7a7cb52a9` | ours, `export_mimi.py --part encoder --seconds 20 --fp16` |
| `mimi_rvq_4cb.bin` | 10,485,760 | `45c5b7ce5a9b12b7c00e6e15cee431220b04a1495f61601c89a5fb964eca2d6a` | ours, `export_quantizer.py` |
| `mimi_decoder_20s_fp16.tflite` | 81,516,256 | `aba8cd03026dc962be0c429635c21fce53bf38292dcb62c5c64e07a542baa309` | ours, `export_mimi.py --part decoder --seconds 20 --fp16` (re-exports byte for byte) |
| `mimi_sparse_v1.bin` | 23,587,537 | `02cdcd5caccef920b0fdf39b28163dfad48c5ca7c66d8050b9030ac15d84624a` | ours, table id 1, `build_tables.py` + `golden.py` |
| `rnnoise_weights_blob.bin` | 14,751,424 | `1b99898350e75656c77d068162fea402afe51eff15dc751989b1e9f53b98bf91` | Xiph's RNNoise model (BSD-3-Clause), as a weights blob for `packages/traxvoice_rnnoise` |

For RNNoise: `NOTICE-RNNoise.txt` (809 bytes,
`f18cd399ea620522e5a83b94e363b0d74287beb54785701d7c4460dced5bf19d`) and
`LICENSE-RNNoise-BSD-3-Clause.txt` (1,612 bytes,
`45d37ca1cdb278c088e1aa85e0e65ca3a534ed86a28dcc96ca16810248a61d35`).

Beside them, as the photo models have: `NOTICE.txt` (2,234 bytes,
`7a169e3c9ab81bdea5c6dfd4fe269506cba7fbbb8178796b120accf9096c3baa`), crediting
Kyutai, LibriSpeech and DEMAND and saying how each file was made, and
`LICENSE-CC-BY-4.0.txt` (18,656 bytes,
`9e5f1b3c610b9c2da5c313bf81d577a7d1acec686bdb0384edefa6df0f90cd94`). All
CC-BY-4.0 (Mimi's licence; credit Kyutai).

**Live since 2026-12-12**, the RNNoise files a few hours after the first
Mimi files, and our encoder and its NOTICE.txt after that. The folder holds
exactly these 9 files: Kyutai's two 2 s encoder graphs
(`mimi_enc_conv_fp16.tflite` `ed26b976…`, `mimi_enc_tx_fp16.tflite`
`56eaaa6e…`) and the first NOTICE.txt (`256b59dc…`), hosted at first, were
deleted the same day on the owner's go (they answer 404). Everything above was uploaded by TRAXMAPMAKER on the owner's
go and checked from the public URLs: size, a 206 Range answer and the SHA-256
of a full download. Headers: `Cache-Control: public, max-age=31536000, immutable,
no-transform`; models `application/octet-stream`, the two texts `text/plain`.
Keys are never overwritten: a new version goes to `models/voice/v2-litert/`
and needs the owner's go again. The built files are also kept in
`~/code/claude-repos/mimi-entropy-data/voice-v1/` on UMBUNTU 1.

## Open questions

1. **GPU**: whether to add the GPU accelerator to the LiteRT binding, or accept
   CPU speed on older phones (a Galaxy S20 decodes a 20 s window in 2.6 s).
2. **Memory**: a 10 s decoder graph beside the 20 s one, chosen by free memory.

## LiteRT test (2026-12-12, `tool/mimi_entropy/litert_mimi.py`)

- **The export is faithful**: on the same 2 s of audio, LiteRT's tokens match
  PyTorch's 99.8% of the time (fp16 rounding), and `mimi_rvq.bin` holds exactly
  PyTorch Mimi's quantizer.
- **Plain 2 s pieces cost 9% more bits**: each piece starts with no context, so
  about 20% of tokens differ from whole-clip encoding.
- **Overlapping windows cost nothing in bits**: windows step 0.96 s (12
  frames), each keeps its last 12 frames and uses the 13 before as context.
  2 codebooks, final tables: clean 12.44 bits/frame (whole-clip 12.45), café
  14.28 (14.14). The walk recording: 13 packets, 1,438 bytes (whole-clip 1,439).
  **The tables need no rebuild**; the price is twice the encoder runs.
- **Decoding in 2 s windows doesn't work**: clicks and strange sounds at the
  joins (listening test), whatever the overlap or crossfade. Distance from a
  whole-clip PyTorch decode (log-spectral, 2 codebooks): 2 s windows 1.75-1.87
  dB, PyTorch itself through 2 s windows 1.67-1.77 dB, so it's the window, not
  LiteRT. Mimi's decoder needs history: 4 s windows 1.36 dB, 8 s 0.48, 12 s
  0.17, 20 s with 4 s context 0.10 (the noise floor: the same decode on CPU vs
  GPU).
- **Our own 20 s decoder graph** (`export_mimi.py --part decoder`) matches: 0.23 dB, fp32
  and fp16 alike; it decodes a 20 s window in 0.48 s on this PC's CPU
  (8 threads). fp16 weights: 81.5 MB.
- **The encoder's 2 s windows are fine**: decoded and compared with the
  recording, whole-clip tokens 7.05 dB, overlapping 2 s windows 7.13 dB, plain
  2 s pieces 7.19 dB.
- So at first: Kyutai's encoder in overlapping 2 s windows, our 20 s decoder.
  Then the owner chose our own export for both sides (see "Encoder windows").

## Encoder windows (2026-12-12)

20 LibriSpeech chapters cut to 60 s, encoded by PyTorch Mimi in windows and
compared with encoding each whole note at once:

| Window | Context | Codes equal to whole-note (cb 1 / 2 / 3 / 4) | 2-cb bits/frame |
|---|---|---|---:|
| whole note | | 100% | 12.13 |
| 2 s (Kyutai's graphs) | 1 s | 86 / 86 / 67 / 54% | 12.16 |
| 10 s | 4 s | 94 / 97 / 91 / 86% | 12.13 |
| 20 s | 4 s | 96 / 99 / 96 / 93% | 12.16 |

Bits hardly change, but tokens drift with short windows. Our 20 s encoder
export (fp32 115 dB SNR to PyTorch; fp16 70 dB) gives the same codes as
PyTorch through the same windows (99.0-99.9%, fp16 and fp32 alike), so the
fp16 file is used. Only the first part (whole-note equality) is not reachable
with any fixed window: Mimi's encoder carries its whole history.

On the Android emulator and the Galaxy S20, with the encoder loaded per window
run: the Dart encoder gives **the same codes as Python** (100%), the chain
carries the walk recording as 13 packets (1,362 bytes), and a window run takes
about 1 s on the emulator and 2.5-3 s on the S20 (debug build), peaking at about
1.3 GB like the decoder; between runs a recording holds about 290 MB, the app's
own.

## Android emulator test (2026-12-12)

A throwaway Flutter app ran the three graphs on the Pixel 9 emulator (Android
16, x86_64, 4 cores) through `traxpix_litert`'s LiteRT 2.3.0 binding, as the
app will, with the x86_64 library from the same pinned LiteRT AAR:

| Graph | Load | Run | vs desktop LiteRT |
|---|---:|---:|---:|
| `mimi_enc_conv_fp16` (2 s) | 198 ms | 129 ms | 129 dB SNR |
| `mimi_enc_tx_fp16` (2 s) | 103 ms | 9 ms | 122 dB SNR |
| `mimi_decoder_20s_fp16`, 7 notes | 191 ms | 535-550 ms a 20 s window (first 1.1 s) | 113-117 dB SNR |

- The outputs match the desktop's to float rounding; the decoded walk sounds the
  same.
- **Memory**: the app's RSS peaks at about 1.26 GB while the decoder runs a 20 s
  window (its audio-rate layers), and falls back to 205 MB when the models are
  closed (no leak). The photo code checks for 1.05-1.4 GB free before its
  models; voice needs the same check, and a 10 s decoder graph (about half the
  peak) for phones with less memory.

## Phone test: Galaxy S20 (2026-12-12)

The same test app, built for arm64 with the app's own arm64 LiteRT library, on
the owner's Galaxy S20 (SM-G981U1, Snapdragon 865, Android 13), 4 threads.
(A debug build, so the files could be copied in with `run-as`; LiteRT runs
native code either way.)

| Graph | Load | Run | vs desktop LiteRT |
|---|---:|---:|---:|
| `mimi_enc_conv_fp16` (2 s) | 94 ms | 137 ms | bit-identical |
| `mimi_enc_tx_fp16` (2 s) | 83 ms | 26 ms | 122 dB SNR |
| `mimi_decoder_20s_fp16`, 7 notes | 205 ms | 2.5-2.8 s a 20 s window | 113-117 dB SNR |

- **Recording keeps up easily**: an encoder window every 0.96 s costs about
  0.16 s.
- **Playing a note waits about 2.6 s** on this 2020 phone before the sound
  starts (the 20 s window decodes before playback); longer notes play the
  first window while the next decodes. The GPU option or a 10 s graph would
  shorten the wait.
- **Memory peaks at about 1.28 GB** while decoding, as on the emulator.
- The decoded walk matches the desktop's (largest sample difference 3.5e-6).

## Order of work

0. ~~Measure LiteRT Mimi in Python~~ and ~~export our own decoder~~: done,
   see "LiteRT test".
1. ~~`traxvoice`: range coder, tables, packets, chain; golden vectors pass in
   Dart~~: done (2026-12-12). `packages/traxvoice`: `RangeEncoder` /
   `RangeDecoder` (the same bytes as `rangecoder.py`, exact on the web too),
   `VoiceTables`, `VoicePacker` / `voiceBodies` / `readVoiceBody` (metadata
   byte, a packet limit that stops the note, table id 0 as plain 11-bit
   indices), `VoiceQuantizer`, and `voicePauses` / `voiceShorten` /
   `voiceHalve`. `MeshTraxKind.voice` is 6. 21 tests against Python's golden
   vectors (`test/golden/`: the coder, the quantizer, the trimming) and a leak
   test; the 5 that need the model files skip unless `TRAXVOICE_MODELS`
   names a folder with them. CI runs the package with the others.
2. ~~RNNoise native build and FFI; leak test~~: done (2026-12-12).
   `packages/traxvoice_rnnoise`: Xiph's RNNoise at 70f1d256 (the commit
   pyrnnoise 0.4.6 builds, so it matches the tables' training) compiled by a
   native-assets hook (66 KB for arm64), without its weights; they load at run
   time from `weights_blob.bin` (14.75 MB, SHA-256
   `1b99898350e75656c77d068162fea402afe51eff15dc751989b1e9f53b98bf91`, written by
   RNNoise's own `dump_weights_blob`), downloaded with the voice models.
   `RnnoiseWeights` and `RnnoiseDenoiser`: loaded while recording, buffers
   reused per 10 ms frame, `dispose` plus a `NativeFinalizer`. One upstream bug
   fixed in our copy: `rnnoise_model_from_buffer` left `model->file` unset, so
   freeing the model crashed (`third_party/rnnoise/README.meshtrax.md`).
   On this PC it matches pyrnnoise (speech probability within 0.02, audio
   above 40 dB SNR); on the Android emulator the weights load in 44 ms, 1 s of
   audio denoises in 22 ms, the speech probability is within 0.0003 of
   pyrnnoise's, and 100 load-and-free cycles leave memory where it was.
3. ~~Mimi on LiteRT (shared binding); round trip on a phone~~: done
   (2026-12-12). `packages/traxvoice_litert`, a Flutter package on
   `traxpix_litert`'s binding (shared, not copied; its `ImageCodecFile` also
   lists the voice files): `MimiEncoder` (first Kyutai's 2 s graphs; now our
   own 20 s graph, loaded per window run, fed audio as it comes, codes out as
   soon as a window is done),
   `MimiDecoder` (our 20 s graph, 20 s windows with 4 s context), and
   `kVoiceModelFiles` / `kVoiceModelLicences` (the 10 hosted files). A
   throwaway app ran the whole chain on the Android emulator and the Galaxy
   S20:
   - the Dart encoder, fed 0.2 s at a time, gives **the same codes as
     Python** (100% on all 4 codebooks); the Dart decoder matches Python to
     113-117 dB SNR;
   - from 48 kHz audio (RNNoise, VAD trimming, halving, encoder, packets,
     back, decoder) the walk recording's 7 notes, 97 s, go as 67 s in 13
     packets (1,368-1,373 bytes); every round trip exact;
   - Galaxy S20 (debug build): RNNoise about 0.13 s and the encoder about
     0.2 s per second of audio, the decoder about 3 s per 20 s window; memory
     peaks at about 1.4 GB while decoding and comes back when the models are
     disposed.
4. ~~`VoiceMesh`, store, recorder, the 5/15 limit~~: done (2026-12-12).
   - **`DtpChat`** (`lib/services/dtp_chat.dart`): the chat side of a
     transfer, moved out of `TrexMesh` so Trex and voice notes share one copy:
     filing rows, sending at a photo's pace against the photo waits, repeats
     and Delivered, the strip, Send again, Ask for the rest, put away.
     `TrexMesh` keeps its API and its tests pass unchanged; their fake radio
     is shared (`test/services/dtp_chat_radio.dart`).
   - **`VoiceMesh`**: kind 6, `ChannelRequestKind.voicePackets` (3, added to
     channel-requests.md with Trex's 2), `voice_packets.json`, rows
     "🎙 0:37 a3" (length from the packets' heads, no tables needed),
     `VoiceMesh.maxPackets(freq)` (5 / 15), `heard()` for the packets of a
     note that didn't all arrive. **`VoiceStore`**: each note's bodies by
     row, a lost packet kept as nothing. Started at launch on every platform.
   - **`VoiceChain`** (traxvoice_litert): RNNoise, the streaming trimmer
     (`VoiceTrimmer`) and halver (`VoiceHalver`), Mimi, packets, as the audio
     comes; exactly the offline chain's audio (host tests, filter on and off).
     With the filter off the original audio goes 960 samples late: RNNoise's
     output lags its input by 20 ms at 48 kHz too (measured against
     pyrnnoise), and its speech probabilities fit the denoised audio. Before
     the first packet fills, "time left" assumes 7.4 / 4.3 / 3.1 s per packet
     (2 / 3 / 4 codebooks), then the note's own.
   - **`VoiceRecording`**: the chain in a worker isolate per recording,
     everything freed before it exits. **`decodeVoiceNote`**: a note to audio
     in a worker (`Isolate.run`), runs of packets decoded together, silence
     as long as an average packet for a lost one. **`voiceHasRoom`**: 1.4 GiB
     free, by the photos' own check (`imageCodecHasRoom`).
   - App: **`VoiceRecorder`** (`record` 7.2.0: 48 kHz 16-bit mono; asks for
     the microphone on the first recording; stops when the packets are full,
     or after 5 minutes) and **`VoicePlayer`** (`just_audio` 0.10.6: a WAV in
     the temporary folder, the last note's kept). Permissions: `RECORD_AUDIO`,
     `NSMicrophoneUsageDescription` (iOS, macOS), macOS `audio-input`.
   - **Android emulator** (Pixel 9 image, x86_64, debug; a throwaway
     integration test with LiteRT's x86_64 library, not committed): the walk
     recording, 96 s at 48 kHz in 0.1 s chunks, became 64.7 s of speech in 9
     packets (1,341 bytes) in 5.7 s; its codes equal Python's encoder on the
     same 24 kHz audio for all 809 frames (4 windows), and the host chain gives
     that audio sample for sample. With 5 packets it stopped full. Decoding
     the 64.7 s took 2.7 s, also with packet 2 lost (65.4 s, the gap silent).
     The app's memory was 511 MB at the start and 579 MB at the end.
   - Found on the way: 16-bit samples (the microphone's) and float samples of
     the same audio flip 2 of 2,186 of RNNoise's speech decisions on one note,
     which moves its trimming by 0.64 s. The trimming is that sensitive near
     the 0.5 threshold; nothing to fix.
5. ~~Receiving strip, card, incomplete notes, settings, download, the
   recording button~~: done (2026-12-12).
   - **Shared, not copied**: `ModelDownloads` (photo and voice models through
     the map downloader), `ModelDownloadSection` (the model in settings),
     `ModelLicencesScreen`, and `DtpReceivingStrip` / `DtpSendLine` (the
     strip above the composer, "Packet 2 of 5" and Send again under a card of
     mine). Photos and TREX use them unchanged.
   - **Voice model** (`VoiceModelDownloads`): a `voice` folder in the photo
     model's, so it moves to and from an SD card with it; started where
     photos run.
   - **Settings** (App settings, Messaging, under Photos; `VoiceSettings`):
     Voice notes on/off (off until turned on, as photos), the voice model,
     the noise filter (on) and sound quality: Low / Medium / High
     = 2 / 3 / 4 codebooks (High by default), "about 7.4 / 4.3 / 3.1 s of
     speech in each packet".
   - **Recording**: a Voice note tile in the composer's tray (where voice
     notes are on) checks the radio, the voice model ("Get voice notes"
     otherwise) and the wait after a photo, TREX or note through repeaters,
     then opens a sheet that records at once: the speech kept and about how
     much is left, Stop, or it stops by itself when full. Then Listen (the
     draft decoded and played), Record again, or Send; it says when the
     next photo, TREX or note will wait, and that an open channel's members
     can hear it. Closing the sheet drops the recording.
   - **Card** in the bubble: Play/Stop, the length, "Getting it ready…"
     while decoding, a bar while it plays, "3 of 4 packets" for a note that
     didn't all arrive, "needs a newer MeshTrax" for unknown tables, "Play it
     on your phone" on Linux and Windows, "Get voice notes" without the
     model.
   - **Strip** above the composer: "Voice note from Ada: 2 of 5", lost
     packets, Ask for the rest, and once its time ran out Play what came.
   - 59 strings, in all 18 languages.
   - **After a review** (a fresh agent, 2026-12-12), fixed before the phone
     test:
     - **Mimi's turn** (`MimiTurn`): a recording holds it from its start
       until its worker has exited, decoding a note while it decodes, so
       the encoder and decoder never load together, not even right after a
       cancel or while a stopped decode finishes. A worker that hangs is
       stopped after 2 minutes.
     - The player plays one note at a time and decodes again when the
       packets changed (a draft recorded again, the rest of a note), never
       writing over the file another plays.
     - Recording stops a note that plays (it would be recorded), a cancel
       while the microphone starts drops the recording, a failure says "The
       recording stopped", and a send after the radio went says so.
     - A note that didn't all arrive is filed in the chat quietly with what
       came, as a photo's incomplete line is: it plays, says "3 of 4
       packets", asks for the rest from its row, and the rest fills in the
       same row.
     - Free memory checked before every encoder window.
     - Shared with photos and TREX, not copied: the turn-on-and-download
       dialog (`enableWithModel`), the wait after a photo or TREX
       (`mustWaitForRepeaters`), the packet-body files (`BodyFiles`).
     - RNNoise's Windows build exports its functions (`WIN32`).
6. ~~TRAXMAPMAKER uploads~~ (done with stage 3); a test APK; a two-phone test on
   the mesh; then the PR.
