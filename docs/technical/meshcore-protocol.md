# MeshCore Protocol Reference

> **What this is:** The byte-by-byte reference for how MeshCore radios talk: the packets radios send each other over the air, and the frames (messages) the app exchanges with its own radio over Bluetooth, USB or Wi-Fi. It is checked against the MeshCore firmware source.
>
> **Who it's for:** developers working on MeshTrax.
>
> **Status:** live reference, kept up to date.
>
> New to the terms? See the [glossary](../glossary.md).

> **Purpose:** Reference for humans and AI agents working on MeshTrax. Read this BEFORE opening
> any `MeshCore/` C++ files. Everything here is verified directly against the firmware source in
> `./MeshCore` (companion radio `FIRMWARE_VER_CODE 14`, v1.18.0). When you discover new protocol
> details, update this file instead of leaving the knowledge in a chat log.
>
> **Last full verification:** 2026-07-12, against `MeshCore/examples/companion_radio/MyMesh.cpp`
> and `MeshCore/src/`. **1.18.0 delta (ver code 13 → 14) verified 2026-10-15** against tag
> `companion-v1.18.0`: companion CLI (CMD 66 / RESP 29, `TXT_TYPE_CLI_COMMAND`), contact flag
> 0x10, unsolicited 0x8C, nameless channel slots, multi-interface builds — see §5 "Companion CLI".

There are **two distinct protocols** described here — don't mix them up:

1. **The radio wire format** (§1–§3): what LoRa packets look like in the air, node to node.
2. **The serial frame protocol** (§4–§5): what the app exchanges with the companion radio over
   BLE/USB. One frame = one command or one response; byte 0 is always the command/response code.

**Contents**
- [1. Radio Packet Wire Format](#1-radio-packet-wire-format)
- [2. Route Types](#2-route-types)
- [3. Payload Types](#3-payload-types)
- [4. Serial Frame Protocol (App ↔ Companion Radio)](#4-serial-frame-protocol-app--companion-radio)
- [5. Frame Layouts (verified byte-by-byte)](#5-frame-layouts-verified-byte-by-byte)
- [6. Path Mechanics](#6-path-mechanics-firmware-level)
- [7. Login Handshake Flow](#7-login-handshake-flow)
- [8. Regions and Flood Scoping](#8-regions-and-flood-scoping)
- [9. Size Limits and Timeouts](#9-size-limits-and-timeouts)
- [10. App-Side Path Resolution](#10-app-side-path-resolution-resolvepathselection)
- [11. App Architecture Overview](#11-app-architecture-overview)
- [12. Known Bugs and Gotchas](#12-known-bugs-and-gotchas-do-not-re-introduce)
- [13. Key Source Files](#13-key-source-files-reference-only--do-not-modify)

---

## 1. Radio Packet Wire Format

Every over-the-air packet has this structure:

```
[header: 1 byte]
[path_len: 1 byte]           ← encodes BOTH hop count AND hash size (see below)
[path_bytes: variable]       ← hopCount × hashSize bytes
[payload_len: 1 byte]
[payload: variable]
[transport_codes: 4 bytes]   ← ONLY present when route is TRANSPORT_FLOOD or TRANSPORT_DIRECT
```

### The `header` byte (`Packet.h`)
```
bits [1:0]  = ROUTE_TYPE   (2 bits)
bits [5:2]  = PAYLOAD_TYPE (4 bits)
bits [7:6]  = PAYLOAD_VER  (2 bits, currently always 0)
```

### The `path_len` byte (`Packet.h`) — this encoding appears everywhere

The same byte encoding is used on air, in the `ContactInfo.out_path_len` field, and in serial
frames that carry a path. **It is the single source of truth for hop count** — never derive the
hop count by scanning path bytes.

```
bits [5:0]  = hop count (0–63 intermediate hops)
bits [7:6]  = hash_size - 1   →  0 = 1-byte hashes, 1 = 2-byte, 2 = 3-byte
```

Firmware (`Packet.h`): `getPathHashCount() = path_len & 63`, `getPathHashSize() = (path_len >> 6) + 1`.
Dart (`meshcore_protocol.dart`): `extractPathHopCount()`, `extractPathHashSize()`, `encodePathLenByte()`.

**Special value:** `path_len = 0xFF` = `OUT_PATH_UNKNOWN` → no known path, must flood.

A 0-hop direct packet has `path_len = 0x00` and **zero path bytes — this is valid**. An N-hop
packet carries N × hashSize path bytes, one hash per intermediate node, in traversal order.

---

## 2. Route Types

| Constant | Value | Meaning |
|----------|-------|---------|
| `ROUTE_TYPE_TRANSPORT_FLOOD` | `0x00` | Flood + transport codes (scoped) |
| `ROUTE_TYPE_FLOOD` | `0x01` | Unscoped flood, path builds up as it propagates |
| `ROUTE_TYPE_DIRECT` | `0x02` | Direct route, path supplied by sender |
| `ROUTE_TYPE_TRANSPORT_DIRECT` | `0x03` | Direct + transport codes |

`isRouteFlood()` = TRANSPORT_FLOOD or FLOOD · `isRouteDirect()` = DIRECT or TRANSPORT_DIRECT ·
`hasTransportCodes()` = TRANSPORT_FLOOD or TRANSPORT_DIRECT

---

## 3. Payload Types

| Constant | Value | Description |
|----------|-------|-------------|
| `PAYLOAD_TYPE_REQ` | `0x00` | Authenticated request (dest/src hashes + MAC) |
| `PAYLOAD_TYPE_RESPONSE` | `0x01` | Response to REQ or ANON_REQ |
| `PAYLOAD_TYPE_TXT_MSG` | `0x02` | Text message (dest/src hashes + MAC) |
| `PAYLOAD_TYPE_ACK` | `0x03` | Simple ACK (4-byte hash) |
| `PAYLOAD_TYPE_ADVERT` | `0x04` | Node advertising its identity |
| `PAYLOAD_TYPE_GRP_TXT` | `0x05` | Group text message (channel hash + MAC) |
| `PAYLOAD_TYPE_GRP_DATA` | `0x06` | Group datagram (data_type u16 + len + blob) |
| `PAYLOAD_TYPE_ANON_REQ` | `0x07` | Anonymous request — used for LOGIN |
| `PAYLOAD_TYPE_PATH` | `0x08` | Path return packet (can embed an extra payload) |
| `PAYLOAD_TYPE_TRACE` | `0x09` | Path trace (SNR collection per hop) |
| `PAYLOAD_TYPE_MULTIPART` | `0x0A` | Multi-part packet |
| `PAYLOAD_TYPE_CONTROL` | `0x0B` | Control/discovery packet |
| `PAYLOAD_TYPE_RAW_CUSTOM` | `0x0F` | Raw bytes, custom encryption |

---

## 4. Serial Frame Protocol (App ↔ Companion Radio)

Max frame size: **176 bytes** (`MAX_FRAME_SIZE` in `BaseSerialInterface.h` — was 172 before
transport codes added 4 bytes). Byte 0 is always the command or response code. Lengths below
include the command byte.

The app declares which protocol version it speaks via `CMD_DEVICE_QUERY` byte 1
(`app_target_ver` in firmware). **MeshTrax sends 3**, which selects the V3 message frames
(codes 16/17) over the legacy ones (codes 7/8).

**Multi-interface builds (v1.17+, widespread in v1.18):** BLE+WiFi companions run one
`MultiSerialInterface`. Every response and push is written to **every** connected interface, and
a request does not remember which interface it came from. The offline message queue, contact
iterator, `app_target_ver` and pending request tags are shared. So with two apps connected (e.g.
phone on BLE, PC on WiFi) each app sees the other's replies, and "the next SENT is mine" stops
being true. These builds have no USB interface (USB is the debug log).

### 4.1 Commands (App → Companion)

Commands implemented by MeshTrax are **bold**. `✗` = firmware replies `RESP_CODE_DISABLED` or
"unsupported" in the default build.

| Code | Constant | Frame after cmd byte | Notes |
|------|----------|----------------------|-------|
| 1 | **`CMD_APP_START`** | `[app_ver][reserved x6][app_name…]` | Reply: SELF_INFO. Bytes 1–7 are ignored/reserved |
| 2 | **`CMD_SEND_TXT_MSG`** | `[txt_type][attempt][timestamp x4][pubkey_prefix x6][text…]` | Min len 14. Reply: SENT or ERR. txt_type 3 needs fw v14+ (older: ERR 1) |
| 3 | **`CMD_SEND_CHANNEL_TXT_MSG`** | `[txt_type][channel_idx][timestamp x4][text…]` | **No null terminator** — every byte after the header counts as text and is transmitted |
| 4 | **`CMD_GET_CONTACTS`** | `[since x4]?` | Optional `since` filters by `lastmod`. Replies: CONTACTS_START, CONTACT…, END_OF_CONTACTS |
| 5 | **`CMD_GET_DEVICE_TIME`** | — | Reply: CURR_TIME |
| 6 | **`CMD_SET_DEVICE_TIME`** | `[epoch_secs x4]` | Rejected if earlier than current RTC |
| 7 | **`CMD_SEND_SELF_ADVERT`** | `[flood]?` | 1 = scoped flood, 0/absent = zero hop |
| 8 | **`CMD_SET_ADVERT_NAME`** | `[name…]` | No terminator needed; frame length delimits |
| 9 | **`CMD_ADD_UPDATE_CONTACT`** | see §5 contact frame | Also how the app **sets a contact's stored path** |
| 10 | **`CMD_SYNC_NEXT_MESSAGE`** | — | Reply: one queued message frame, or NO_MORE_MESSAGES |
| 11 | **`CMD_SET_RADIO_PARAMS`** | `[freq_hz x4][bw_hz x4][sf][cr][repeat]?` | `repeat` = client repeat, fw v9+. Valid: freq 150k–2.5M kHz, sf 5–12, cr 5–8, bw 7k–500k Hz |
| 12 | **`CMD_SET_RADIO_TX_POWER`** | `[dbm int8]` | −9 … MAX_LORA_TX_POWER |
| 13 | **`CMD_RESET_PATH`** | `[pub_key x32]` | Sets contact's `out_path_len = 0xFF` (flood) |
| 14 | **`CMD_SET_ADVERT_LATLON`** | `[lat x4][lon x4][alt x4]?` | int32 LE, degrees × 1e6 |
| 15 | **`CMD_REMOVE_CONTACT`** | `[pub_key x32]` | |
| 16 | **`CMD_SHARE_CONTACT`** | `[pub_key x32]` | Broadcasts contact zero-hop |
| 17 | **`CMD_EXPORT_CONTACT`** | `[pub_key x32]?` | Empty = export SELF as advert packet |
| 18 | **`CMD_IMPORT_CONTACT`** | `[advert_packet…]` | Min len 98 (needs pubkey + signature) |
| 19 | **`CMD_REBOOT`** | `"reboot"` | Literal ASCII guard string |
| 20 | **`CMD_GET_BATT_AND_STORAGE`** | — | Reply: BATT_AND_STORAGE |
| 21 | `CMD_SET_TUNING_PARAMS` | `[rx_delay x4][airtime_factor x4]` | Values ×1000 |
| 22 | **`CMD_DEVICE_QUERY`** | `[app_target_ver]` | Reply: DEVICE_INFO. Sets protocol version for message frames |
| 23 | `CMD_EXPORT_PRIVATE_KEY` ✗ | — | Disabled unless built with `ENABLE_PRIVATE_KEY_EXPORT` |
| 24 | `CMD_IMPORT_PRIVATE_KEY` ✗ | `[key x64]` | Disabled unless built with `ENABLE_PRIVATE_KEY_IMPORT` |
| 25 | `CMD_SEND_RAW_DATA` | `[path_len][path…][payload x4+]` | Direct only. v14+: `path_len` is the §1 encoding (width bits honoured); before, a raw byte count |
| 26 | **`CMD_SEND_LOGIN`** | `[pub_key x32][password…]` | Reply: SENT, then push LOGIN_SUCCESS/FAIL |
| 27 | **`CMD_SEND_STATUS_REQ`** | `[pub_key x32]` | Reply: SENT, then push STATUS_RESPONSE |
| 28 | `CMD_HAS_CONNECTION` | `[pub_key x32]` | OK if keep-alive connection active |
| 29 | **`CMD_LOGOUT`** | `[pub_key x32]` | Stops keep-alive connection |
| 30 | **`CMD_GET_CONTACT_BY_KEY`** | `[pub_key x32]` | Reply: CONTACT frame |
| 31 | **`CMD_GET_CHANNEL`** | `[channel_idx]` | Reply: CHANNEL_INFO |
| 32 | **`CMD_SET_CHANNEL`** | `[channel_idx][name x32][psk x16]` | Only 128-bit PSKs; 32-byte PSK frames are rejected. v14+: a slot with an empty name receives nothing, so never write a keyed slot nameless |
| 33–35 | `CMD_SIGN_START/DATA/FINISH` | | Multi-frame Ed25519 signing of up to 8 KB |
| 36 | **`CMD_SEND_TRACE_PATH`** | `[tag x4][auth x4][flags][path…]` | `flags & 0x03` = hash width − 1. Path must be non-empty |
| 37 | `CMD_SET_DEVICE_PIN` | `[pin x4]` | 0 or 100000–999999 |
| 38 | **`CMD_SET_OTHER_PARAMS`** | `[manual_add][telem_modes][adv_loc_policy][multi_acks]` | `telem_modes`: base bits[1:0], loc bits[3:2], env bits[5:4] |
| 39 | **`CMD_SEND_TELEMETRY_REQ`** | `[reserved x3][pub_key x32]?` | **Without pubkey the frame must be EXACTLY 4 bytes** (self telemetry, pushed back as 0x8B) |
| 40 | **`CMD_GET_CUSTOM_VARS`** | — | Reply: CUSTOM_VARS, `"name:value,name:value"` text |
| 41 | **`CMD_SET_CUSTOM_VAR`** | `["name:value"]` | Must contain `:` |
| 42 | `CMD_GET_ADVERT_PATH` | `[reserved][pub_key x32]` | Reply: ADVERT_PATH (recently-heard cache) |
| 43 | `CMD_GET_TUNING_PARAMS` | — | Reply: TUNING_PARAMS |
| 50 | **`CMD_SEND_BINARY_REQ`** | `[pub_key x32][req_data x1+]` | First req_data byte = REQ_TYPE_*. Reply: SENT + push BINARY_RESPONSE |
| 51 | `CMD_FACTORY_RESET` | `"reset"` | Formats filesystem and reboots |
| 52 | `CMD_SEND_PATH_DISCOVERY_REQ` | `[0][pub_key x32]` | Forced-flood telemetry req; reply via push 0x8D |
| 54 | `CMD_SET_FLOOD_SCOPE_KEY` | `[0][key x16]?` or `[1]` | `[0]` + key sets per-send scope, `[0]` alone clears, `[1]` forces unscoped (v12+) |
| 55 | **`CMD_SEND_CONTROL_DATA`** | `[ctl_payload…]` | Payload byte 0 must have high bit set. Sent zero-hop |
| 56 | **`CMD_GET_STATS`** | `[stats_type]` | 0 = core, 1 = radio, 2 = packets |
| 57 | `CMD_SEND_ANON_REQ` | `[pub_key x32][data…]` | fw v13+: works for non-contacts too |
| 58 | **`CMD_SET_AUTOADD_CONFIG`** | `[flags][max_hops]?` | Flags: see §5 auto-add |
| 59 | **`CMD_GET_AUTOADD_CONFIG`** | — | Reply: AUTOADD_CONFIG |
| 60 | `CMD_GET_ALLOWED_REPEAT_FREQ` | — | Reply: list of `[lower x4][upper x4]` kHz ranges |
| 61 | **`CMD_SET_PATH_HASH_MODE`** | `[0][mode]` | mode 0–2 → (mode+1)-byte path hashes on air |
| 62 | `CMD_SEND_CHANNEL_DATA` | `[channel_idx][path_len][path…][data_type x2][payload…]` | `path_len = 0xFF` for flood. v14+: payload > 165 bytes → ERR 6 |
| 63 | **`CMD_SET_DEFAULT_FLOOD_SCOPE`** | `[name x31][key x16]` or empty | Empty payload clears the default scope |
| 64 | **`CMD_GET_DEFAULT_FLOOD_SCOPE`** | — | Reply: DEFAULT_FLOOD_SCOPE |
| 65 | `CMD_SEND_RAW_PACKET` | `[priority][raw_packet…]` | Injects a pre-built wire packet |
| 66 | `CMD_RUN_CLI_COMMAND` | `[ascii command…]` | fw v14+. Min 2 chars, no NUL needed. Reply: CLI_REPLY. Older firmware: ERR 1. See §5 "Companion CLI" |

### 4.2 Responses (Companion → App)

| Code | Constant | Description |
|------|----------|-------------|
| 0 | `RESP_CODE_OK` | Generic success (1 byte) |
| 1 | `RESP_CODE_ERR` | Error; byte 1 = error code (§4.4) |
| 2 | `RESP_CODE_CONTACTS_START` | `[count x4]` — total contacts (NOT filtered count) |
| 3 | `RESP_CODE_CONTACT` | Contact frame (§5) |
| 4 | `RESP_CODE_END_OF_CONTACTS` | `[most_recent_lastmod x4]` — use as next `since` |
| 5 | `RESP_CODE_SELF_INFO` | Reply to APP_START (§5) |
| 6 | `RESP_CODE_SENT` | Message accepted for transmission (§5) |
| 7 | `RESP_CODE_CONTACT_MSG_RECV` | Contact message (protocol v<3) |
| 8 | `RESP_CODE_CHANNEL_MSG_RECV` | Channel message (protocol v<3) |
| 9 | `RESP_CODE_CURR_TIME` | `[epoch_secs x4]` |
| 10 | `RESP_CODE_NO_MORE_MESSAGES` | Sync queue empty |
| 11 | `RESP_CODE_EXPORT_CONTACT` | `[advert_packet…]` |
| 12 | `RESP_CODE_BATT_AND_STORAGE` | `[mV x2][used_kb x4][total_kb x4]` |
| 13 | `RESP_CODE_DEVICE_INFO` | Reply to DEVICE_QUERY (§5) |
| 14 | `RESP_CODE_PRIVATE_KEY` | `[key x64]` (only if export enabled) |
| 15 | `RESP_CODE_DISABLED` | Command compiled out of this firmware build |
| 16 | `RESP_CODE_CONTACT_MSG_RECV_V3` | Contact message (protocol v≥3) (§5) |
| 17 | `RESP_CODE_CHANNEL_MSG_RECV_V3` | Channel message (protocol v≥3) (§5) |
| 18 | `RESP_CODE_CHANNEL_INFO` | `[channel_idx][name x32][psk x16]` |
| 19 | `RESP_CODE_SIGN_START` | `[reserved][max_len x4]` |
| 20 | `RESP_CODE_SIGNATURE` | `[signature x64]` |
| 21 | `RESP_CODE_CUSTOM_VARS` | `"name:value,name:value"` text |
| 22 | `RESP_CODE_ADVERT_PATH` | `[recv_timestamp x4][path_len][path…]` |
| 23 | `RESP_CODE_TUNING_PARAMS` | `[rx_delay x4][airtime_factor x4]` (×1000) |
| 24 | `RESP_CODE_STATS` | Byte 1 = stats type; layouts in §5 |
| 25 | `RESP_CODE_AUTOADD_CONFIG` | `[flags][max_hops]` |
| 27 | `RESP_CODE_CHANNEL_DATA_RECV` | `[snr][res][res][channel_idx][path_len][data_type x2][data_len][data…]` |
| 28 | `RESP_CODE_DEFAULT_FLOOD_SCOPE` | `[name x31][key x16]`, or 1 byte if unset |
| 29 | `RESP_CODE_CLI_REPLY` | fw v14+. `[ascii reply…]`, no NUL, ≤ 165 chars, always one frame (§5 "Companion CLI") |

### 4.3 Push Codes (Companion → App, unsolicited)

| Code | Constant | Layout after code byte |
|------|----------|------------------------|
| `0x80` | `PUSH_CODE_ADVERT` | `[pub_key x32]` — advert from an existing contact |
| `0x81` | `PUSH_CODE_PATH_UPDATED` | `[pub_key x32]` — re-fetch via GET_CONTACT_BY_KEY |
| `0x82` | `PUSH_CODE_SEND_CONFIRMED` | `[ack_hash x4][trip_time_ms x4]` |
| `0x83` | `PUSH_CODE_MSG_WAITING` | (1 byte) — poll with SYNC_NEXT_MESSAGE |
| `0x84` | `PUSH_CODE_RAW_DATA` | `[snr×4 i8][rssi i8][0xFF][payload…]` |
| `0x85` | `PUSH_CODE_LOGIN_SUCCESS` | `[permissions][pubkey_prefix x6]` + new form: `[server_timestamp x4][acl_perms][fw_ver_level]` |
| `0x86` | `PUSH_CODE_LOGIN_FAIL` | `[reserved][pubkey_prefix x6]` |
| `0x87` | `PUSH_CODE_STATUS_RESPONSE` | `[reserved][pubkey_prefix x6][status_data…]` |
| `0x88` | `PUSH_CODE_LOG_RX_DATA` | `[snr×4 i8][rssi i8][raw wire packet…]` (§5) |
| `0x89` | `PUSH_CODE_TRACE_DATA` | `[reserved][path_len][flags][tag x4][auth x4][hashes…][snrs…][final_snr]` |
| `0x8A` | `PUSH_CODE_NEW_ADVERT` | Full contact frame (§5) — newly discovered node |
| `0x8B` | `PUSH_CODE_TELEMETRY_RESPONSE` | `[reserved][pubkey_prefix x6][CayenneLPP data…]` |
| `0x8C` | `PUSH_CODE_BINARY_RESPONSE` | `[reserved][tag x4][data…]` — match tag to RESP_CODE_SENT. v14+: also sent **unsolicited** for any response matching no pending request (late replies, sensor telemetry pushes) — always match by tag and drop unknown tags |
| `0x8D` | `PUSH_CODE_PATH_DISCOVERY_RESPONSE` | `[reserved][pubkey_prefix x6][out_path_len][out_path…][in_path_len][in_path…]` |
| `0x8E` | `PUSH_CODE_CONTROL_DATA` | `[snr×4 i8][rssi i8][path_len][control payload…]` |
| `0x8F` | `PUSH_CODE_CONTACT_DELETED` | `[pub_key x32]` — evicted by overwrite-oldest |
| `0x90` | `PUSH_CODE_CONTACTS_FULL` | (1 byte) |

### 4.4 Error Codes (byte 1 after RESP_CODE_ERR)

| Code | Constant |
|------|----------|
| 1 | `ERR_CODE_UNSUPPORTED_CMD` |
| 2 | `ERR_CODE_NOT_FOUND` |
| 3 | `ERR_CODE_TABLE_FULL` |
| 4 | `ERR_CODE_BAD_STATE` |
| 5 | `ERR_CODE_FILE_IO_ERROR` |
| 6 | `ERR_CODE_ILLEGAL_ARG` |

---

## 5. Frame Layouts (verified byte-by-byte)

### Contact frame — `RESP_CODE_CONTACT` (3), `PUSH_CODE_NEW_ADVERT` (0x8A)
Source: `writeContactRespFrame()`. `CMD_ADD_UPDATE_CONTACT` (9) uses the **same layout** with the
cmd byte at [0]; on write, lat/lon and lastmod are optional trailing fields.
```
[0]         code
[1..32]     pub_key (32 bytes)
[33]        type  (ADV_TYPE_*)
[34]        flags (bit0 favourite; bit1 telem base; bit2 telem loc; bit3 telem env;
                   bit4 0x10 = may run CLI commands on this radio, v14+)
                   CMD 9 overwrites ALL bits: always write back the radio's byte,
                   changing only the bit you mean to.
[35]        out_path_len  ← path_len byte encoding (§1). 0xFF = no path, 0x00 = 0-hop direct.
                            AUTHORITATIVE hop count = low 6 bits. Do not scan path bytes.
[36..99]    out_path (64 bytes, zero-padded)
[100..131]  name (32 bytes, null-padded)
[132..135]  last_advert_timestamp (uint32 LE)
[136..139]  gps_lat (int32 LE, degrees × 1e6)
[140..143]  gps_lon (int32 LE, degrees × 1e6)
[144..147]  lastmod (uint32 LE, device RTC)
```
Total: 148 bytes.

### `CMD_SEND_TXT_MSG` (2) — also used for repeater and companion CLI commands
```
[0]       = 2
[1]       = txt_type: 0 = TXT_TYPE_PLAIN (ACK expected), 1 = TXT_TYPE_CLI_DATA (no ACK),
            2 = TXT_TYPE_SIGNED_PLAIN, 3 = TXT_TYPE_CLI_COMMAND (no ACK, fw v14+;
            command to another COMPANION — keep 1 for repeaters/rooms/sensors)
[2]       = attempt (0–3; the on-air payload only keeps 2 bits)
[3..6]    = timestamp (uint32 LE, epoch secs) — for CLI the firmware substitutes its own RTC
[7..12]   = destination pub_key prefix (first 6 bytes)
[13+]     = text (a trailing null is tolerated: firmware re-terminates and uses strlen)
```

### `RESP_CODE_SENT` (6)
```
[0]    = 6
[1]    = 1 if sent via flood, 0 if direct
[2..5] = tag (uint32 LE): expected ACK hash for text msgs, or request tag for
         status/telemetry/binary/trace requests — match against pushes 0x82/0x87/0x8B/0x8C
[6..9] = est_timeout (uint32 LE, ms) — how long to wait before considering it lost
```

### `RESP_CODE_SELF_INFO` (5) — reply to CMD_APP_START
```
[0]      = 5
[1]      = ADV_TYPE (always 1/chat for companion)
[2]      = tx_power_dbm (int8)
[3]      = MAX_LORA_TX_POWER (int8)
[4..35]  = pub_key (32 bytes)
[36..39] = lat (int32 LE, degrees × 1e6)
[40..43] = lon (int32 LE, degrees × 1e6)
[44]     = multi_acks
[45]     = advert_loc_policy (0 = none, 1 = share)
[46]     = telemetry modes, packed (env << 4) | (loc << 2) | base
           each 2-bit field: 0 = deny, 1 = allow-per-contact-flags, 2 = allow-all
[47]     = manual_add_contacts (bit 0 set = auto-add disabled)
[48..51] = freq (uint32 LE, kHz × 1000 i.e. Hz)
[52..55] = bw (uint32 LE, Hz)
[56]     = sf
[57]     = cr
[58+]    = node_name (runs to end of frame)
```

### `RESP_CODE_DEVICE_INFO` (13) — reply to CMD_DEVICE_QUERY
```
[0]      = 13
[1]      = FIRMWARE_VER_CODE (13 for v1.16–1.17, 14 for v1.18.0) — the only capability
           signal; layout unchanged in v14 (no WiFi/CLI flag)
[2]      = max contacts ÷ 2
[3]      = max group channels
[4..7]   = ble_pin (uint32 LE, 0 = unset)
[8..19]  = firmware build date (12 bytes, null-padded)
[20..59] = manufacturer/board name (40 bytes, null-padded)
[60..79] = firmware version string (20 bytes, null-padded)
[80]     = client_repeat (fw v9+)
[81]     = path_hash_mode (fw v10+): 0–2 → (mode+1)-byte path hashes
```

### Message sync frames — replies to `CMD_SYNC_NEXT_MESSAGE` (10)

The app polls SYNC_NEXT_MESSAGE (usually after a `PUSH_CODE_MSG_WAITING` tickle) until it gets
`RESP_CODE_NO_MORE_MESSAGES` (10).

`RESP_CODE_CONTACT_MSG_RECV_V3` (16) — contact text / CLI response / signed message:
```
[0]      = 16
[1]      = SNR × 4 (int8)
[2..3]   = reserved (0)
[4..9]   = sender pub_key prefix (6 bytes)
[10]     = path_len byte (§1 encoding) — 0xFF if the packet arrived Direct
[11]     = txt_type (0 plain, 1 CLI data, 2 signed, 3 CLI command — v14+: a contact
           WITHOUT flag 0x10 tried to run this command on our radio; it was not run)
[12..15] = sender_timestamp (uint32 LE)
[16+]    = text — NOT null-terminated, runs to end of frame
           For txt_type 2 (signed, i.e. a room server post): [16..19] = 4-byte
           pubkey prefix of the ORIGINAL AUTHOR (not the room — the room is the
           6-byte prefix at [4..9]), text at [20+]
```

`RESP_CODE_CHANNEL_MSG_RECV_V3` (17) — group channel message:
```
[0]      = 17
[1]      = SNR × 4 (int8)
[2..3]   = reserved (0)
[4]      = channel_idx
[5]      = path_len byte — 0xFF if Direct
[6]      = txt_type (always 0 for channel messages)
[7..10]  = timestamp (uint32 LE)
[11+]    = text as "sender: message" (firmware pre-formats), runs to end of frame
```

Legacy v<3 frames (codes 7 and 8) are identical minus the 3-byte SNR+reserved prefix — all
offsets shift back by 3.

### `RESP_CODE_STATS` (24) — reply to CMD_GET_STATS
```
type 0 (core):    [code][0][battery_mv x2][uptime_secs x4][err_flags x2][tx_queue_len]
type 1 (radio):   [code][1][noise_floor i16][last_rssi i8][last_snr×4 i8][tx_air_secs x4][rx_air_secs x4]
type 2 (packets): [code][2][recv x4][sent x4][sent_flood x4][sent_direct x4]
                           [recv_flood x4][recv_direct x4][recv_errors x4]
```

### `PUSH_CODE_LOG_RX_DATA` (0x88) — raw RX log

Sent for every received LoRa packet (when RX logging is on). Bytes [3+] are the raw wire packet
(§1 format), which includes the path hashes. The **first** path hash is the originating node —
for group messages (whose payload has no sender identity), match it against contact pub_key
prefixes to identify the sender.

### Node discovery via `CMD_SEND_CONTROL_DATA` (55)

Control payload for a repeater discovery sweep (what `buildRepeaterDiscoveryFrame` sends):
```
[0] = 0x80 (CTL_TYPE_NODE_DISCOVER_REQ; bit 0 = prefix_only)
[1] = node type filter bits (1 << ADV_TYPE_*, e.g. 0x04 = repeaters)
[2..5] = tag (uint32 LE, random)
[6..9] = since (uint32 LE, optional — 0 = all)
```
Responders send `CTL_TYPE_NODE_DISCOVER_RESP` (0x90 | node_type) which arrives as push 0x8E:
`[0x90|type][snr×4][tag x4][pub_key x32]`.

### Group text on-air payload (`PAYLOAD_TYPE_GRP_TXT`)
```
[0]     channel_hash (1 byte)
[1..2]  MAC (2 bytes)
[3+]    encrypted: [timestamp x4][txt_type][text "sender: message"]
```

### Auto-add config flags (CMD 58 / RESP 25)
```
bit 0 (0x01) = overwrite oldest non-favourite when contacts full
bit 1 (0x02) = auto-add Chat        bit 2 (0x04) = auto-add Repeater
bit 3 (0x08) = auto-add Room server bit 4 (0x10) = auto-add Sensor
```

### Companion CLI (fw v14+, `MyMesh::handleCommand`)

One text CLI, reachable three ways: locally with `CMD_RUN_CLI_COMMAND` (66), remotely by another
companion with `CMD_SEND_TXT_MSG` txt_type 3, and on the USB rescue console.

**Local:** `[66][ascii]` → `RESP_CODE_CLI_REPLY` `[29][ascii]`. The reply is written
synchronously, one frame, ≤ 165 chars, no NUL. It can still be lost: the ESP32 BLE and WiFi send
queues hold 4 frames and drop on overflow — use a timeout. `reboot`, `poweroff` and `shutdown`
never reply (use `CMD_REBOOT` for a reboot: it flushes pending contact writes, the CLI one
doesn't).

**Correlation prefix:** a command longer than 4 chars with `|` at index 2 (e.g. `"0a|get name"`)
has its first 3 chars echoed at the start of the reply (`"0a|> MyNode"`). Same convention as
repeaters. On multi-interface builds this is the only way to tell your reply from another app's.

**Reply conventions** (inconsistent upstream): `"> value"` = a value, `"OK…"` = success,
`Error, …` / `ERROR: …` / `Error: …` = failure (match case-insensitively), `"Unknown command"` =
not supported by this build. Leading spaces are skipped; matching is exact and case-sensitive, so
no trailing spaces or CR/LF on `get` commands. `set key ` with exactly one trailing space sets an
empty value.

**Remote (txt_type 3):** the sender gets `RESP_CODE_SENT` with ack 0 (no ACK ever). On the
receiving 1.18 companion:
- sender's contact has flag 0x10 → the command runs; the reply comes back as a **txt_type 1** DM
  after 600 ms (`CLI_REPLY_DELAY_MILLIS`), direct if a route is known else scoped flood. Nothing
  is pushed to the receiver's app. No replay protection (repeaters check timestamps; companions
  don't).
- no flag 0x10 → nothing runs, nothing goes back; the receiver's app gets the command as a
  txt_type 3 contact message.
- ≤1.17 receiver → dropped silently. A companion that receives txt_type 1 treats it as a reply
  and shows it to its app, so never send type 1 to a companion.

**Keys (v1.18.0):** radio — `get radio`, `set radio f,bw,sf,cr` (reboot to apply), `get freq`,
`af`, `dutycycle`, `int.thresh`, `cad`, `radio.rxgain`, `tx` (no range check via CLI), `rxdelay`,
`agc.reset.interval`, `path.hash.mode`, `multi.acks`, `txdelay`, `direct.txdelay`. Companion —
`get/set name`, `set pin` (unvalidated), `get/set tz.offset` (−12…14, only the ThinkNode M8
clock uses it), `board`, `ver`, `reboot`, `poweroff`/`shutdown`. Board-specific —
`radio.fem.rxgain/txgain`, T-Beam 1W `fan`. **No `help`, no capability list.**

**CLI-only prefs:** `txdelay`, `direct.txdelay`, `cad`, `int.thresh`, `agc.reset.interval`,
`radio.rxgain`, `tz.offset` and `wifi.*` have no binary command. CLI writes also change fields the
binary frames report (name, pin, tx, radio, multi.acks, path.hash.mode) **without a push** —
re-query DEVICE_INFO / SELF_INFO afterwards.

**WiFi (only `ENABLE_WIFI_INTERFACE` builds — BLE-only builds answer `Unknown command`):**
`set wifi.ssid X` (≤32), `set wifi.pwd X` (≤63), `get wifi.pwd` (**plain text**, also to remote
CLI users), `get wifi.ssid` (`> (not set)` if empty), `get/set wifi.enabled 0|1` (atoi: "on" =
0), `get wifi.status` (`> connected` / `> disconnected`, nothing more), `get wifi.ip`
(`> a.b.c.d` / `> (not connected)`), `set wifi.clear`. Every `set` needs a reboot. WiFi starts
only when enabled AND an SSID is set; it is station-only, DHCP, no mDNS, no hostname. It serves
TCP on **port 5000** (compile-time), one client at a time (a new client kicks the old), **no
authentication**, same `<`/`>` + u16 LE length framing as USB. Wrong password: retries every 10 s
forever (ESP32), BLE keeps working. WiFi on ESP32 inhibits sleep. Probe for WiFi with
`get wifi.enabled` — the protocol has no capability bit.

---

## 6. Path Mechanics (Firmware-Level)

### `ContactInfo` struct (firmware internal)
```cpp
struct ContactInfo {
  mesh::Identity id;          // public key
  char name[32];
  uint8_t type;               // ADV_TYPE_*
  uint8_t flags;
  uint8_t out_path_len;       // path_len byte encoding; OUT_PATH_UNKNOWN (0xFF) = no path
  uint8_t out_path[MAX_PATH_SIZE];
  uint32_t last_advert_timestamp;
  uint32_t lastmod;
  int32_t gps_lat, gps_lon;
  uint32_t sync_since;
};
```

### The core routing decision (`BaseChatMesh.cpp`, `sendMessage()` / `sendLogin()`)
```cpp
if (recipient.out_path_len == OUT_PATH_UNKNOWN) {
    sendFloodScoped(recipient, pkt);   // no path → scoped flood
} else {
    sendDirect(pkt, recipient.out_path, recipient.out_path_len);  // known path → direct
}
```
Setting a valid `out_path_len` via `CMD_ADD_UPDATE_CONTACT` makes the next send go direct
instead of flooding.

### How paths get learned
- `createPathReturn()` (Mesh.cpp) builds a `PAYLOAD_TYPE_PATH` packet containing the **reversed**
  incoming path plus an optional embedded payload (e.g. the login response). Repeaters send this
  after a flood login to teach the companion the return route.
- `onContactPathRecv()` (BaseChatMesh.cpp) receives it, updates `contact.out_path/out_path_len`,
  and fires `PUSH_CODE_PATH_UPDATED` (0x81) to the app.
- `handleReturnPathRetry()`: if a node receives a flood response but already knows a direct path,
  it re-sends its path directly after ~3 s — self-heals a remote side that lost the path.
- The companion also caches paths from adverts of non-contact nodes in a 16-entry "recently
  heard" table, queryable via `CMD_GET_ADVERT_PATH` (42).

### Who opens a routed packet (`Mesh.cpp`, `onRecvPacket`)
Each repeater on a direct route takes its own hash off the front of the path before it passes
the packet on, so a copy's path lists only the hops still to go. While any are left, the
packet belongs to the hop named next: every other radio drops it with `ACTION_RELEASE`
before it checks who the packet is for. Companions run the same code as repeaters here;
the companion's `allowPacketForward` (its client-repeat setting) only decides forwarding.
So the recipient opens a routed DM, request or room post only from the **last** repeater's
copy, or the sender's on a zero-hop route. A copy it hears straight from the sender, or from
an earlier repeater, is dropped unopened even though it is addressed to it. Exceptions:
routed plain ACKs are checked at every hop ("early received ACK", `Mesh.cpp` 79-87; MULTIPART
ACKs are not, see below), and floods are opened from the first copy heard.

Proven 2026-11-19 by MeshCore's own code compiled on a PC with a simulated radio, and on two
radios on 920.000: a routed DM heard directly at +12.5 dB SNR, one fake hop still to go, was
neither opened nor ACKed by a 1.18.0 companion; the same DM with a zero-hop route was.

### Passing copies: MeshTrax opens what the firmware drops
The raw RX log (0x88) still shows those copies. When one is a routed TXT_MSG to this radio
with hops left, from a contact, MeshTrax opens it itself (`lib/helpers/passing_copy.dart`,
the connector's `_openPassingCopy`):
- **Key.** After the first full sync of each connection the app reads the radio's private
  key with `CMD_EXPORT_PRIVATE_KEY` (the export a full backup uses) and keeps it in memory
  only. The shared secret is the firmware's `ed25519_key_exchange`: X25519 of the key's
  clamped first 32 bytes and the contact's key in Montgomery form. A radio built without
  key export answers `RESP_CODE_DISABLED`, and nothing is opened.
- **Open.** `Utils::MACThenDecrypt`: a 2-byte HMAC-SHA256 keyed with the 32-byte secret over
  the ciphertext, then AES-128-ECB with its first 16 bytes. DMs (`TXT_TYPE_PLAIN`) and room
  posts (`TXT_TYPE_SIGNED_PLAIN`, 4-byte author prefix) only.
- **Store.** The app builds the V3 frame the radio would have queued (`queueMessage`,
  path_len 0xFF for routed) and runs it through the usual intake, so the message id,
  notifications and duplicates behave as for any DM. If the radio later opens the last copy
  itself, that is the same message and is dropped as a repeat. Pathfinder is not told:
  the route never finished. The Packet Path screen shows "Picked up on its way, BEEF
  still to go" (`Message.passingCopyHopsLeft`).
- **ACK.** Built as `BaseChatMesh::onPeerDataRecv` builds it: for a DM, 4 bytes of
  SHA-256 over the plaintext and the sender's key, the extended attempt byte and one random
  byte; for a room post, 4 bytes of SHA-256 over the plaintext and this radio's own key.
  Sent as `BaseChatMesh::sendAckTo` sends it: on the radio's stored route to the sender
  (an extra MULTIPART copy first when multi-acks are on, 300 ms apart), or else one flood,
  carrying the default flood scope's transport code when one is set. Once per message,
  however many copies are heard, through `CMD_SEND_RAW_PACKET` (65, companion 1.16+), and
  held until the hops still to go have passed the DM on
  (`TimeoutHelper.passingCopyAckDelayMs`). Older firmware gets the message but no ACK; the
  sender retries until a copy the radio opens, and the radio ACKs that one.
- **The radio's own copy wins.** If the last repeater's copy (or a flood) reaches this radio
  while the app still holds those ACKs, the radio opens it and sends that ACK itself; the
  firmware always ACKs a DM it opens, and `multi_acks` only drops its extra copy. So the app
  drops its stand-in for the radio's ACK, and its second ACK (below) still goes: the radio's
  ACK is the one nobody controls, and the app's second is the one on a good route (owner,
  2026-11-21). When the stand-in's time comes it waits `TimeoutHelper.standInRecheckMs`
  (100 ms) first, on a fresh timer: a busy app can still hold the radio's copy among frames
  it hasn't handled, and an expired timer can run before them (the simulator saw the copy wait
  over a second behind a DM's intake and reply). The ACKs after it wait as long, so the second
  still follows it by 300 ms. A stand-in already sent can't be called back, so then the
  message gets three.
- **Limits.** The RX log carries packets up to 173 bytes (`MAX_FRAME_SIZE` 176 less 3), so
  a long DM, or a shorter one on a long route, is never seen. A scope set by another app
  with `CMD_SET_FLOOD_SCOPE_KEY` (54) is not known to MeshTrax.
- **Pathfinder** hears of each passing copy on its own hook, `onPassingCopyHeard` (contact,
  hops left, width, SNR, the payload as heard), never as a delivered message: the route
  never finished.

### The second ACK, from MeshTrax on another route
With its `multi_acks` set, the firmware's `sendAckTo` sends its extra ACK (a MULTIPART copy)
on the **same** stored route as the first, and a DM that arrived by flood gets only the
flooded PATH+ACK. With Pathfinder on, MeshTrax takes the second ACK over (owner, 2026-11-19:
"either the companion sends two acks or it sends one and the app sends the second"):
- **Two ACKs, always, and no switch** (owner, 2026-11-24). There used to be a Multi-ACKs
  switch whose choice was kept per radio on the phone. A phone with no stored choice read
  it from the radio, and a radio the app itself had left at one ACK (below) then read as
  "off" and was saved as the user's choice; Health check read the radio's setting, not the
  choice, so it complained while the app was sending the second ACK and kept quiet when
  the choice was off. Now nothing is stored and nobody chooses: `_applyAckMode` alone
  decides the radio's `multi_acks`, and `setTelemetryModeBase` writes what it decided.
- **The radio sends one.** While the app is connected, has the radio's key and the firmware
  has `CMD_SEND_RAW_PACKET`, the radio's `multi_acks` is set to 0. Where the app can't send
  the second ACK (Pathfinder off, no key, older firmware), it is set to 1 and the radio
  sends both on its stored route. A manual disconnect sets the radio back to 1; after a
  link that drops, the radio sends one ACK until the app is back, since nothing can be
  written to it by then.
- **The app sends the other**, for every copy of a DM or room post to this radio that it
  can read in the RX log (it computes the exact ACK from the decrypted copy), once per
  send, `TXT_ACK_DELAY` plus 300 ms after the copy, as the extra ACK would follow the
  first. For a passing copy the app sends both ACKs, unless the radio opens its own copy
  first (above): then the radio's ACK and the app's second.
- **Its form is the firmware's extra ACK**: MULTIPART, remaining 1 (`createMultiAck`).
  Repeaters drop a packet they have seen, and `Packet::calculatePacketHash` leaves the path
  out, so a plain copy of the first ACK dies at the first repeater that carried it, and on
  the same route it never gets past the first hop. The MULTIPART one has its own hash and
  gets a new chance at every hop (`forwardMultipartDirect`). A flooded second ACK is plain:
  repeaters don't pass a flooded MULTIPART on.
- **Its route** is the best route **to** the sender that no ACK of this message has taken
  yet, the radio's stored route included (the radio's own ACK rode it, unless the copy came
  by flood). The routes are Pathfinder's, the same list the DM ladder plans with
  (`planAttempts`, floods left out), or the stored route alone when Pathfinder knows none or
  the user pinned one. A message is the contact, the sender's timestamp and the text type,
  which a resend keeps, so each resend brings a new route in: copy 1 PF2, copy 2 PF3, then
  a flood. On a message's first copy with no such route left (one route only), the stored
  route again. The contact is read when the copy is heard, before the keeper can move the
  stored route. The connector reads routes through `graphRouteCandidates` and tests the
  held route with `PathSelection.heldBy`; it imports nothing from Pathfinder.
- **A flooded copy tells Pathfinder who heard the sender first.** A flood's path is the way
  it came, and its first repeater heard the sender. The radio hands the decoded message
  over only a sync round-trip later, too late for this ACK, so the connector raises
  `onFloodCopyOpened` before it asks for the routes, and Pathfinder credits that repeater
  at once (`PathLabAdapter.attributeOpenedCopy`; the decoded message then finds it done).
  Without it the first DM after a contact moved got its second ACK by where they were
  heard before (mesh simulator, 2026-11-21).
- **For a flood copy, the ACK goes back by the repeater that heard it.** Pathfinder ranks a
  contact's doorsteps by their record, so its best route for a message can end where they
  were heard before. An ACK has one shot and the copy's first repeater heard them seconds
  ago: of the routes left, the second ACK takes the first that ends at that repeater
  (`_secondAckPackets`, `heardBy`; same hash width only), and the first one left when none
  does.
- Pathfinder off, or the switch off: the radio does as the switch says, as before.

### ACKs the radio misses, counted by MeshTrax
A companion counts an ACK for its own send through `processAck`, which pushes
`PUSH_CODE_SEND_CONFIRMED`. Two kinds of ACK it hears never get there:
- **A MULTIPART ACK with hops to go.** Only plain ACKs are checked on their way (`Mesh.cpp`
  78-87). A MULTIPART one counts only once its path is used up (300-319), so the extra ACK
  Multi-ACKs sends, and MeshTrax's second ACK, are dropped when heard from the ACKing radio
  or an earlier repeater. Each repeater that passes one on also sends a plain ACK
  (`forwardMultipartDirect` → `routeDirectRecvAcks`), so this is rare.
- **An ACK for a send the radio no longer waits on.** `expected_ack_table` holds the last 8
  sends (`EXPECTED_ACK_TABLE_SIZE`, overwritten in a circle, emptied on a restart), and
  MeshTrax's retries each take a slot.

The RX log still shows them. For each plain ACK, MULTIPART ACK, or path reply to this radio
carrying an ACK (opened with the passing-copy key, `PassingCopyOpener.pathReplyAck`), the
connector (`_noteAckHeard`) checks the code against the DMs still waiting
(`MessageRetryService.waitingForAck`) and the repeater commands it tracks. A match gets
`TimeoutHelper.heardAckGraceMs` (1 s): the radio pushes the RX log line just before it
handles the packet, so its own confirmation comes first when it counts the ACK. A send still
waiting after that is confirmed as if the radio had, with the trip time measured from its
`RESP_CODE_SENT`, and the log says "The radio missed ACK …". The ACK code is in the clear,
so plain and MULTIPART ACKs need no key.

### Attempts that share an ACK code
`composeMsgPacket` hashes only `attempt & 3` into the ACK, so attempts 0 and 4 of one DM (and
a parked rung's resends, by design) share a code: with Max Message Retries at 5, the first
attempt (a route) and the fifth (a flood). The ACK itself tells them apart
(`BaseChatMesh::onPeerDataRecv`):
- a flooded copy is answered with a path reply carrying the ACK, a routed copy with a plain
  (and MULTIPART) ACK;
- the 6-byte ACK's fifth byte is copied from the DM's tail: the attempt number when above 3
  (`composeMsgPacket` hides it there), else 0. In a path reply the padding is zeroes too, so
  only a number above 3 is trusted there. And at attempts 0-3, when the 5 header bytes plus
  the text (as sent) fill their AES blocks exactly, there is no padding: the receiver reads
  that byte past its decrypted data, from an uninitialized buffer (`Mesh.cpp`), so for such a
  send any byte fits (`_blindAttemptByte`).

The connector keeps what it saw of each ACK in the RX log (`HeardAck`) for the grace, and
`MessageRetryService.handleAckReceived` picks the attempt it fits (`_rungAcked`). When it
can't tell (the ACK wasn't seen), no route is credited or failed for those attempts, and no
flood is counted delivered; the DM is still delivered.

### The way back a flood teaches
A radio answers the **first** copy of a flood it hears, and the answer hands the sender
that copy's path as their route to it: a flooded DM gets a path return carrying
`packet->path` (`BaseChatMesh::onPeerDataRecv`), a flooded path reply gets a reciprocal
path carrying `pkt->path` (`Mesh::onRecvPacket`), and the sender stores it whatever it held
(`onContactPathRecv`: "we just replace the current out_path regardless").
- **The trap.** A copy heard straight from a far repeater is always the first, because the
  nearer repeaters only pass on what that one sent. The sender is then told a route that
  ends at a repeater this radio hears now and then. Their ACKs and routed DMs come only by
  that repeater's own transmission; a nearer repeater hears them but isn't on the route, so
  it passes nothing on. Seen in the simulator on 2026-11-24, and in the owner's data: his
  radio heard one such repeater directly 1,098 times against 5,027 packets heard passing it
  and then his own repeater, and one of a contact's last five flooded DMs came from it
  first. The sender's missed ACKs then look like failed sends.
- **No correction is sent.** 1.12.0 had one (`MeshCoreConnector._repairWayBack`): when the
  first copy's last repeater was not one Pathfinder would start this radio's routes at and
  a later copy of the same packet came through one that is, the app sent the sender the
  later copy's path, direct, as a path packet of the firmware's own kind. It was taken out
  after the first field run (2026-11-26), for three reasons:
  - It sent a path, not a ranked route. A later copy of a flood is by nature a slower,
    longer path than the first, and there was no limit: a contact five repeaters away was
    sent routes of 9 and 14 repeaters, nine packets in twenty minutes. Pathfinder was never
    asked.
  - It judged the far repeater by whether it hears this radio. For a packet coming this
    way what counts is whether this radio hears the repeater. Of the packets the owner's
    own repeater passed on from the one in question, his radio had also heard that
    repeater's own copy for 26 to 79% a day (channel messages, 2026-11-19 to 26).
  - The app opens a routed DM from any repeater's copy the radio hears, and the firmware
    checks plain ACKs at every repeater. So a way back is as good as the chance of hearing
    the packet from at least one repeater on it, not as good as its last repeater alone.
  `PassingCopyOpener.wayBackPacket` still builds the packet; nothing calls it.
- **How much it matters** depends on how often the far repeater is heard directly. At the
  owner's one copy in five, the simulator put it at 1 to 7 lost ACKs in about 80 routed
  tries; at 65% it dominated. It also depends on how often the sender floods: every
  delivered flood teaches the way back again, right or wrong, so a sender that stays on
  its route keeps a wrong lesson longer (simulator: 48 s when the next send flooded, two
  to three minutes when the sends stayed on the route).

### A routed packet heard passed on, and the same packet sent again
The radio logs every packet it receives before it handles it (`Dispatcher::checkRecv`,
`logRxRaw`), so the RX log carries its first repeater's copy of a routed packet the radio
itself just sent: the same payload, the path shorter by the hops already done (each
repeater takes itself off the front, `removeSelfFromPath`).
- **Telling it is mine** (`PassingCopyOpener.openOwn`). A TXT_MSG whose source byte is
  this radio's and whose MAC passes with the secret shared with a contact whose first key
  byte is the destination byte. Inside are the timestamp, the attempt number (its low two
  bits in the flags byte; the whole number in the byte after the text's terminator when
  it is above 3, `composeMsgPacket`) and the text. A contact sharing this radio's first key
  byte is left out: a packet to them reads the same as one from them.
- **What it says.** The hops left are the tail of the route the attempt went out on, so
  the repeater just before that tail sent this copy. It received the packet, and so did
  every repeater before it; the first of them heard this radio.
- **A repeater passes a routed packet on once.** `Mesh::onRecvPacket` forwards a direct
  packet only when `!_tables->wasSeen(pkt)`, and the receiver opens a text packet only
  then too. The hash covers the payload type and payload, not the path
  (`Packet::calculatePacketHash`). The sending radio marks its own packet seen and sends
  it whatever the table says (`Mesh::sendDirect`, `sendFlood`).
- **The same attempt number, timestamp and text give the same bytes** (AES-128-ECB, zero
  padded, nothing random). So handing the radio the same `CMD_SEND_TXT_MSG` a second
  time is a retry of the first hop alone: a repeater that missed the first copy passes
  this one on, a repeater that passed the first on drops it, and the receiver never gets
  two. The expected ACK is the same. This is why a new try of a message must carry a new
  attempt number, and why a copy that must NOT be dropped (a parked message sent again)
  takes a number of its own (`MessageRetryService._resendAttempt`).
- **A MeshTrax DM keeps its packet.** The app builds it, not the radio, and part of it
  (the readings of the repeaters the sender hears best) moves with every packet heard.
  So the app keeps each try's packet and hands the radio those bytes again for its
  second copy, flood or routed (`_meshTraxSent`). Built again, the copy was a new packet:
  the repeater passed both on, and a flood flooded the mesh a second time.
- **How long to listen** (`TimeoutHelper.passOnWaitMs`): this radio's airtime, the
  repeater's longest wait before it passes a routed packet on (`getDirectRetransmitDelay`,
  0 to 5 x airtime x `direct_tx_delay_factor`, 0.3 by default), its airtime, and a second
  for a busy channel. About 2 s at 0.3 s airtime. The airtime is the packet's that went:
  a MeshTrax DM's own size, which its sender gives the retry ladder, or a standard DM's.
- **A late pass-on counts.** A busy repeater passes a packet on later than its longest
  random wait (field: 1.66 s after the radio took a 58-byte packet, 1.48 s for a 56-byte
  one). Running out, the watch only sends the second copy, or, after the second, notes
  the try as unheard; the try is settled when its ACK wait ends. A pass-on heard before
  then counts in full and starts the ACK wait again.
- **The second copy never goes out late.** The app holds every send until the radio has
  been quiet, which after a message came in is several seconds. The attempt's ACK wait
  stops while the copy waits and starts again when the radio takes it (`RESP_CODE_SENT`).
  A copy whose attempt has ended meanwhile is not sent (`MessageRetryService.awaitsAck`):
  it carries that attempt's bytes, so it would be taken for the next attempt, and a
  repeater that had passed the first copy on would drop it. A copy whose attempt was
  heard passed on while it waited is not sent either. An attempt counts as "not passed
  on" only when both copies went out and nothing of it was heard by the end of its ACK
  wait.
- **Limits.** A repeater's table holds 160 hashes (`SimpleMeshTables`), so on very busy
  air it can have forgotten the first copy and pass the second on as well; the receiver
  then drops it, unless it has forgotten too. A repeater that hears this radio and is not
  heard by it says nothing by its silence, so the app listens only for a repeater it heard
  in the last 10 minutes (a flood's last hop, or its own advert).

### ADV_TYPE constants
| Value | Meaning |
|-------|---------|
| 0 | `ADV_TYPE_NONE` — transient/anon entry, never saved |
| 1 | `ADV_TYPE_CHAT` | 2 | `ADV_TYPE_REPEATER` |
| 3 | `ADV_TYPE_ROOM` | 4 | `ADV_TYPE_SENSOR` |

---

## 7. Login Handshake Flow

### When the app has NO saved path (or flood override)
1. App calls `preparePathForContactSend()` → `clearContactPath()` (companion sets `out_path_len = 0xFF`)
2. App sends `CMD_SEND_LOGIN` → companion sees `OUT_PATH_UNKNOWN` → `sendFloodScoped()`
3. Repeater receives `PAYLOAD_TYPE_ANON_REQ` as a flood packet, validates password
4. Repeater embeds the login response in a `PAYLOAD_TYPE_PATH` packet (`createPathReturn`) and
   sends it via `sendFloodReply()` scoped to the incoming transport region
5. Companion stores the returned path → fires `PUSH_CODE_PATH_UPDATED` (0x81), and delivers the
   embedded response → fires `PUSH_CODE_LOGIN_SUCCESS` (0x85)
6. App reacts to 0x81 with `CMD_GET_CONTACT_BY_KEY` → subsequent CLI commands go direct

### When the app has a saved direct path
1. App pushes the path via `CMD_ADD_UPDATE_CONTACT`, then sends `CMD_SEND_LOGIN` → `sendDirect()`
2. Repeater receives the login as a **Direct** packet → `recv_pkt_region = NULL` (§8.3)
3. Its reply falls back to a **global (unscoped) flood** — which is **blocked** if the repeater's
   wildcard region has `REGION_DENY_FLOOD` set → the companion never hears back → timeout

**Workaround:** always let the initial login flood (`preparePathForContactSend` without a forced
override). The flood login teaches both sides the path; later CLI traffic goes direct. See
`repeater_login_dialog.dart`. Do NOT force direct mode for login.

---

## 8. Regions and Flood Scoping

Regions let repeaters **limit which flood packets they forward**, so floods stay within their
intended geographic or logical scope.

### 8.1 Data model

```cpp
struct RegionEntry {        // RegionMap.h, max 32 entries
  uint16_t id;              // unique region ID (0 = wildcard/root)
  uint16_t parent;          // parent region ID (tree structure)
  uint8_t flags;            // REGION_DENY_FLOOD (0x01) | REGION_DENY_DIRECT (0x02, reserved)
  char name[31];
};
```

- **Wildcard** (`id = 0`, name `"*"`) — the root. Packets without a recognized transport code fall
  here. Its `REGION_DENY_FLOOD` flag is the "no global flood" switch.
- **Home region** — where this repeater lives (used for advert scoping).
- **Default region** — used when sending by default.

### 8.2 Region names → transport keys

| Name prefix | Key derivation |
|-------------|----------------|
| `#name` (or bare `name`) | Auto hashtag: SHA256 of `"#" + name` — no pre-shared key needed |
| `$name` | Private: pre-shared key loaded from `TransportKeyStore` (file-based) |

`TransportKey` is 16 bytes. `calcTransportCode(packet)` derives a uint16 from key + packet
contents; that goes in `packet.transport_codes[0]`.

### 8.3 Incoming packet classification (repeater)

`filterRecvFloodPacket()` runs on every incoming flood packet:
- `TRANSPORT_FLOOD` → match transport code against known regions → `recv_pkt_region`
- `FLOOD` (unscoped) → wildcard region, **unless** wildcard has `REGION_DENY_FLOOD` → `NULL`
- Direct packets → always `NULL` (no region)

### 8.4 Forwarding decision

`allowPacketForward()` drops a flood packet when: forwarding is disabled, the hop limit is
reached, or **`recv_pkt_region == NULL`**. That last rule is the global-flood block: the wildcard
`REGION_DENY_FLOOD` flag IS "REPEATER_NO_GLOBAL_FLOOD".

> **Why direct login fails on many repeaters:** a Direct packet has no region. When the repeater
> replies with `sendFloodReply()`, there's no region to scope to, so it sends an unscoped global
> flood — which neighbouring repeaters (and itself) drop if their wildcard denies floods.

### 8.5 Scoped replies (repeater)

`sendFloodReply()` re-uses the incoming packet's region key (`ROUTE_TYPE_TRANSPORT_FLOOD`) when
one was recognized; otherwise it falls back to an unscoped flood.

### 8.6 Companion-side scoping

The companion radio's `sendFloodScoped()` (MyMesh.cpp override, **not** the no-op in
`BaseChatMesh`) works like this:
- `send_unscoped` set (via `CMD_SET_FLOOD_SCOPE_KEY [1]`, v12+) → plain unscoped flood
- otherwise use `send_scope` (per-send override via `CMD_SET_FLOOD_SCOPE_KEY [0][key]`) if set,
  else `_prefs.default_scope_key` (set via `CMD_SET_DEFAULT_FLOOD_SCOPE`, 63)
- a null (all-zero) key → unscoped flood

**Practical implication:** if the user set a default scope key on their companion, ALL their
traffic (including logins) goes out scoped to that key. Repeaters without a matching region
silently drop it — flood failures with no obvious cause. Query the scope with
`CMD_GET_DEFAULT_FLOOD_SCOPE` (64).

### 8.7 Region hierarchy

Regions form a tree under the wildcard. Each node has its **own** transport key — parent keys do
not unlock children.
```
* (wildcard — global)
└── California
    ├── NorCal
    └── SoCal
        └── Interlaken (local)
```
A repeater configured only with the "Interlaken" key forwards Interlaken-scoped floods but not
California-scoped ones.

---

## 9. Size Limits and Timeouts

### Size constants (`MeshCore.h`, `BaseSerialInterface.h`, `BaseChatMesh.h`)

| Constant | Value | Meaning |
|----------|-------|---------|
| `MAX_FRAME_SIZE` | 176 | Serial frame size, including code byte. The USB/TCP codec must accept all 176 (it capped at 172 until 2026-10) |
| `MAX_PACKET_PAYLOAD` | 184 | On-air payload size |
| `MAX_PATH_SIZE` | 64 | Path buffer, bytes |
| `MAX_TEXT_LEN` | 160 | Max message text (10 × CIPHER_BLOCK_SIZE) |
| `PUB_KEY_SIZE` | 32 | |
| `SIGNATURE_SIZE` | 64 | |
| Contact name | 32 | Including null terminator |

Message length in practice: direct messages max **160 bytes** of UTF-8; channel messages max
**160 − (senderNameLen + 2)** because the firmware prepends `"name: "` inside the encrypted
payload. The Dart helpers `maxContactMessageBytes()` / `maxChannelMessageBytes()` implement this.

### Send timeout formulas (companion `MyMesh.cpp` + `BaseChatMesh`)

```
flood_timeout  = 500 + 16 × airtime_ms
direct_timeout = 500 + (airtime_ms × 6 + 250) × (hopCount + 1)
```
(`SEND_TIMEOUT_BASE_MILLIS 500`, `FLOOD_SEND_TIMEOUT_FACTOR 16`, `DIRECT_SEND_PERHOP_FACTOR 6`,
`DIRECT_SEND_PERHOP_EXTRA_MILLIS 250`.) The firmware reports its own estimate in
`RESP_CODE_SENT[6..9]` — prefer that over recomputing. Dart's `calculateMessageTimeout()`
mirrors the same formula for pre-send UI estimates.

### Time on air
`airtime_ms` above is the radio's own (`RadioLibWrapper::getEstAirtimeFor`, RadioLib's
`getTimeOnAir`), and the app's estimate (`calculateLoRaAirtime`, used by every wait it
works out itself) follows the radio's two settings:
- **Preamble**: 32 symbols at SF8 and below, 16 above (`RadioLibWrappers.h`
  `preambleLengthForSF`, from companion firmware 1.16). The app used to count 8, so every
  packet came out 24 symbols short: 49 ms at SF7, 62.5 kHz, where a standard DM is 173 ms,
  not 124 (found with the simulator, 2026-12-02).
- **Low data rate optimisation**: on when a symbol lasts 16 ms or more (RadioLib's
  automatic choice; `CustomLR2021Wrapper.h`), not from SF11.

---

## 10. App-Side Path Resolution (`resolvePathSelection`)

Priority order:
1. `contact.pathOverride != null`:
   - `< 0` → force flood
   - `>= 0` → use `pathOverrideBytes` with `pathOverride` hops (direct)
2. `forceFlood` or `contact.pathLength < 0` → flood
3. `autoSelection` provided → use auto-selected path
4. Fall through to `contact.path` / `contact.pathLength` from the device

**Important:** after a flood login the device pushes 0x81 → the app calls
`CMD_GET_CONTACT_BY_KEY` → `contact.pathLength`/`contact.path` update. Because `pathOverride` is
null, subsequent sends automatically use the new device path — this is what makes CLI commands go
direct after the first flood login.

---

## 11. App Architecture Overview

| Class | File | Responsibility |
|-------|------|---------------|
| `MeshCoreConnector` | `lib/connector/meshcore_connector.dart` | BLE/USB transport, frame encode/decode, contact state, all protocol commands |
| protocol helpers | `lib/connector/meshcore_protocol.dart` | All frame builders/parsers and protocol constants (verified against firmware) |
| `PathHistoryService` | `lib/services/path_history_service.dart` | Per-contact path ACK history, flood stats, recent paths |
| `RetryService` | `lib/services/retry_service.dart` | Automatic message retry with path rotation |
| `AppSettingsService` | `lib/services/app_settings_service.dart` | Persisted user preferences |
| `ContactStore` | `lib/services/contact_store.dart` | Persistent contact storage |
| `PathSelectionDialog` | `lib/widgets/path_selection_dialog.dart` | UI for manually specifying a path |
| `PathManagementDialog` | `lib/widgets/path_management_dialog.dart` | UI for choosing from recent ACK paths |
| `RepeaterLoginDialog` | `lib/widgets/repeater_login_dialog.dart` | Login handshake, retry loop, timeout logic |

### Key connector methods for path management
- `preparePathForContactSend(contact)` → pushes the right path to the companion before sending
- `setContactPath(contact, pathBytes, hopCount)` → `CMD_ADD_UPDATE_CONTACT` with path bytes
- `clearContactPath(contact)` → sets `out_path_len = 0xFF` on the companion
- `setPathOverride(contact, pathLen, pathBytes)` → app-level override, optionally synced to device
- `resolvePathSelection(contact)` → current effective path without pushing to device

### Contact model fields relevant to routing
| Field | Meaning |
|-------|---------|
| `contact.pathLength` | Hop count decoded from the device's `out_path_len` byte (−1 = flood) |
| `contact.path` | Device-reported path bytes, sliced to hopCount × hashSize |
| `contact.pathHashSize` | Hash width (1–3 bytes), from `out_path_len` upper bits |
| `contact.pathOverride` | App override: null = auto, −1 = force flood, ≥0 = direct with N hops |
| `contact.pathOverrideBytes` | Path bytes for the override |

---

## 12. Known Bugs and Gotchas (Do Not Re-introduce)

Previously debugged issues. Check here before touching related code.

### Bug (fixed 2026-11): a flood the ladder chose went out on the radio's stored route
**File:** `lib/connector/meshcore_connector.dart` (`_putRoute`), `lib/models/path_selection.dart`
**Symptom:** a flood attempt went out on a route (field, 2026-11-21: "was asked to go as a
flood but the radio sent it on its stored route"), so a try meant for everyone took one route.
**Cause:** `CMD_RESET_PATH` was sent before a flood only when the contact list showed a route,
and the list can lag the radio: a route learned while its read-back timed out.
**Rule:** a flood the ladder chose always sends the reset. That covers Pathfinder's floods, the
firmware ladder's floods after its route tries, a manual resend and a flood the user set. Only
the radio's route where the list shows none (`PathSelection.flood` with `RouteSource.firmware`,
from `resolvePathSelection`) clears just a route the list shows, so one only the radio knows is
kept.

### Bug (fixed 2026-11): a route learned while a DM waited carried it, the planned one got the credit
**File:** `lib/connector/meshcore_connector.dart` (`sendOnRoute`, `_sendMessageDirect`)
**Symptom:** a reply sent right after a contact's flooded DM went out on the route their PATH
had just named, while Pathfinder was told the route the ladder planned had delivered it (mesh
simulator, 2026-11-21: a home doorstep credited with reaching someone 30 km away).
**Cause:** the route is written, then the DM waits seconds for a quiet radio; a PATH from the
contact in that wait replaces the stored route (`BaseChatMesh::onContactPathRecv`). The path
lock stops only the app's own writes.
**Rule:** when the radio learned a route from the contact during the wait
(`PUSH_CODE_PATH_UPDATED`), the attempt's route is chosen again (`rechooseRoute`) and written
just before the frame, and the attempt is recorded on it.

### Bug (fixed 2026-10): USB/TCP decoder dropped 173–176-byte frames
**File:** `lib/services/usb_serial_frame_codec.dart`
**Symptom:** over USB or WiFi/TCP, a DM with 157–160 text bytes, long channel messages and big
RX-log frames vanished; the decoder skipped the header and rescanned inside the payload.
**Cause:** the codec capped payloads at 172 after the firmware's `MAX_FRAME_SIZE` grew to 176.
**Rule:** the cap is `maxFrameSize`, nothing else.

### Bug (fixed 2026-07): contact hop count derived by scanning path bytes
**File:** `lib/models/contact.dart`
**Symptom:** contacts with valid stored paths showed as "Direct"/0 hops; pathLen tests failed.
**Root cause:** `Contact.fromFrame` re-derived the hop count via `PathHelper.getHopCount`, which
stops at the first hop byte equal to 0x00 — but the firmware's `path_len` byte (low 6 bits) is
the sole source of truth (§1).
**Fix:** use `extractPathHopCount(pathLenByte)` directly. Never scan path bytes for a count.

### Bug (fixed 2026-07): self-telemetry frame was 5 bytes, firmware wants exactly 4
**File:** `lib/connector/meshcore_protocol.dart` (`buildSendTelemetryReq`)
The firmware's self-telemetry branch requires `len == 4` exactly (`[39][reserved x3]`). The
builder wrote 4 reserved bytes → 5-byte frame → `ERR_CODE_UNSUPPORTED_CMD`. Always 3 reserved
bytes; the optional 32-byte pubkey follows for remote requests.

### Bug (fixed 2026-07): channel messages transmitted a trailing null byte
**File:** `lib/connector/meshcore_protocol.dart` (`buildSendChannelTextMsgFrame`)
For `CMD_SEND_CHANNEL_TXT_MSG` the firmware treats **every byte after the 7-byte header as text**
(`sendGroupMessage(..., len - 7)`) — a trailing null gets encrypted and sent over the air.
Do not append a terminator. (`CMD_SEND_TXT_MSG` is different: the firmware re-terminates and
uses `strlen`, so a trailing null there is merely tolerated.)

### Bug (fixed 2026-07): bogus `msg*Offset` constants / dead `Message.fromFrame`
Removed. They described a `[code][pubkey x32][timestamp][flags][text]` layout that never existed
in the companion firmware. The real layouts are in §5. If you need to parse contact messages,
use `parseContactMessageText()` or the connector's sync-message handling.

### Bug: 0-hop path tap silently did nothing
**File:** `lib/widgets/path_management_dialog.dart`
0-hop paths have **empty path bytes** (valid!). Guard must be
`if (path.hopCount > 0 && path.pathBytes.isEmpty)`, not `if (path.pathBytes.isEmpty)`.

### Bug: forced-flood regression in login dialog
**File:** `lib/widgets/repeater_login_dialog.dart`
Login dialog once forced `pathLen: -1` before every login, so logins always flooded even with a
stored direct path. Use `preparePathForContactSend(repeater)`, which respects the saved override.

### Bug (fixed 2026-07): room posts clipped 4 chars, author shown as "Unknown [<hex of text>]"
**Files:** `lib/connector/meshcore_connector.dart` (`_parseContactMessage`), `lib/screens/chat_screen.dart`
**Symptom:** every incoming room server post lost its first 4 characters and its author showed as
`Unknown [....]` whose hex was actually the missing text bytes (e.g. `49742069` = "It i").
**Root cause:** the parser skipped the signed message's 4-byte author prefix (correct, see §5) but
discarded it, while `fourByteRoomContactKey` and five display sites assumed the prefix was still
embedded in the text — so the first 4 TEXT chars became the "author key" and were stripped from
display. The real author identity never survived parsing.
**Fix:** the parser keeps the 4 bytes read after the timestamp as `fourByteRoomContactKey`; the
text is stored complete and no display site strips it. Never `substring(4)` room message text.

### Bug (fixed 2026-12): room posts dropped when the radio's clock runs ahead
**Files:** `lib/connector/meshcore_connector.dart` (`wireTimestampFor`), `lib/services/message_retry_service.dart`
**Symptom:** logged in to a room, Status, Telemetry and the CLI all work, but every post fails
after 4 tries: no ACK, and the room's status shows it was never stored.
**Root cause:** a room keeps the newest time it has had from each member and drops anything
stamped earlier as a replay (`simple_room_server` `onPeerDataRecv`, no answer at all). The
companion stamps a login and CLI commands with the radio's own clock (CMD_SEND_TXT_MSG in
`companion_radio/MyMesh.cpp`, "to avoid tripping replay protection"), but a post with the app's
time. A radio 7 h 36 m ahead of its phone logged in, and every post after it was older than the
login. The app cannot wind the radio's clock back (§ CMD_SET_DEVICE_TIME).
**Fix:** a DM to a room carries the radio's time when the radio is ahead (the skew read at
connect), and its ACK is expected for that time. A DM to anyone else keeps the phone's time,
which its receiver shows. Left: a radio whose clock was ahead and is later set right still
finds its posts and logins refused until real time passes the room's stored time.

### Gotcha: a fast companion clock survives restarts and power-offs (1.19)
CMD_SET_DEVICE_TIME only moves the clock forward (`companion_radio/MyMesh.cpp`, `secs >= curr`),
and the companion has no CLI command for time (`time`, `clock sync`, `clkreboot` are
repeater/room only). At every start-up the companion sets its clock to its newest contact's
lastmod + 1 s (`bootstrapRTCfromContacts`, `BaseChatMesh.cpp`), and a heard contact's lastmod is
the radio's own clock: once fast, the fast time is saved with the contacts and comes back on every
start, power-off included. Upstream: issue meshcore-dev/MeshCore#3050; open PRs #3195, #3061,
#3534, #3741; FAQ PR #3551. Seen 2026-12-11 on a Heltec V4, 7 h 36 min fast, 193 of 325 contacts
stamped in the future.
**In the app:** the chats show "Radio clock is … fast" (`deviceClockWarning`, over 5 min); its
popup's Fix the clock (`fixFastRadioClock`) reads every contact, writes back each one stamped
later than now with the phone's time (CMD_ADD_UPDATE_CONTACT's trailing lastmod), and sends
CMD_REBOOT, which saves the contacts first. The radio starts from about now and the next connect
sets it forward. A contact sync cursor later than now is dropped (`staleSyncCursor`), and a
restored backup never writes a lastmod later than now (`restoredLastmod`).

### Bug (fixed 2026-12): Room users listed the reply's padding as users
**File:** `lib/connector/meshcore_protocol.dart` (`parseAccessList`)
A GET_ACCESS_LIST answer comes decrypted in whole 16-byte blocks, so it can end in zero bytes.
Read as 7-byte entries, they showed as read-only users "000000000000". An all-zero entry is
padding.

### Gotcha: direct login times out on many repeaters
Direct packets have no region → the repeater's reply becomes an unscoped global flood → blocked
by wildcard `REGION_DENY_FLOOD` (§7, §8.4). Let the initial login flood; do NOT force direct.

### Gotcha: 0-hop override logs `bytesLen: null`
Setting a 0-hop override stores an empty (not null) `Uint8List`; `copyWith` logs null for empty
lists. Cosmetic only — the device receives the correct frame.

### Gotcha: companion scope key can silently kill floods
If the companion has a default scope key set, all its floods are scoped (§8.6). Repeaters without
a matching region drop them even when global floods are allowed. Check
`CMD_GET_DEFAULT_FLOOD_SCOPE` when floods mysteriously vanish.

---

## 13. Key Source Files (Reference Only — Do Not Modify)

| File | What to find there |
|------|-------------|
| `MeshCore/src/Packet.h` | ROUTE_TYPE_*, PAYLOAD_TYPE_*, the path_len byte encoding |
| `MeshCore/src/MeshCore.h` | Size constants (MAX_PACKET_PAYLOAD, MAX_PATH_SIZE, …) |
| `MeshCore/src/Mesh.h` / `Mesh.cpp` | createXxx()/sendXxx() signatures; onRecvPacket() routing dispatch |
| `MeshCore/src/helpers/ContactInfo.h` | ContactInfo struct, OUT_PATH_UNKNOWN |
| `MeshCore/src/helpers/BaseChatMesh.h/.cpp` | MAX_TEXT_LEN, sendMessage(), sendGroupMessage(), onContactPathRecv(), handleReturnPathRetry() |
| `MeshCore/src/helpers/BaseSerialInterface.h` | MAX_FRAME_SIZE (176) |
| `MeshCore/src/helpers/RegionMap.h/.cpp` | RegionEntry, RegionMap, transport key derivation |
| `MeshCore/src/helpers/TransportKeyStore.h` | TransportKey, calcTransportCode() |
| `MeshCore/examples/companion_radio/MyMesh.cpp` | **The serial protocol**: all CMD_/RESP_/PUSH_ constants and `handleCmdFrame()` — every frame layout in §4–§5 comes from here |
| `MeshCore/examples/companion_radio/MyMesh.h` | FIRMWARE_VER_CODE, REQ_TYPE_* |
| `MeshCore/examples/companion_radio/NodePrefs.h` | TELEM_MODE_*, ADVERT_LOC_* |
| `MeshCore/examples/simple_repeater/MyMesh.cpp` | Repeater side: login handling, filterRecvFloodPacket(), allowPacketForward(), sendFloodReply(), node discovery, REQ_TYPE_GET_ACCESS_LIST (0x05) / GET_NEIGHBOURS (0x06) |
