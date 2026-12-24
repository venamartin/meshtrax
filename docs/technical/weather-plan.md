# Weather cards: implementation plan

> **What this is:** how MeshTrax builds the reader side of [the weather proposal](../proposals/weather-format.md): cards, pins, updates and cancels.
>
> **Status:** plan, reviewed once (2026-12-10), revised, and approved by the owner with the four choices below. Built: weather cards were released in 1.14.1.
>
> **Owner's decisions (2026-12-10):** build cards, pins and updates/cancels now. The "Weather warnings" notification setting and the map's `r=` circle come later. Every open question takes its recommendation: send `Weather:` and read `Wx:` too; keep `Notice:` + `wx=`; `Alert:` without `wx=` is a general alert, and `id`/`act` work on every notice; a channel cancel greys the card and stays pinned; no MeteoAlarm table yet. It is its own PR.
>
> **The owner's four choices after the review (2026-12-10):** a warning is crimson, its own colour next to SOS (accents `0xFFFF80AB` dark, `0xFFC2185B` light); a watch takes the Repeater share's orange (`0xFFFFB74D`, `0xFFEF6C00`); a dismissal covers an alert across its updates and it pins again only when an update raises its level; cancels, tests and reports never notify, now.

## What changes, in one line each

1. **Parse** `Alert:`, `Weather:` and `Wx:`, and read `wx=`, `id=`, `act=` and `src=` on notices and alerts.
2. **Read a UTC offset** in `expires=` with the `ZonedTime` parser that is already there.
3. **Resolve** updates and cancels once per chat list, in one pure function, from a table of chat kind × act. Nothing new is stored.
4. **Pin** warnings below SOS and above events and lesser alerts with the notices. A report, a cancel or a test never pins.
5. **Draw** alert cards in their level's colour, and report cards with chips in the user's units.
6. **Docs:** message-format.md gains a Weather section; the proposal's status says what is built.

## 1. Parsing (`lib/helpers/structured_message.dart`)

- **Keywords:** `_header` gains `alert|weather|wx`. That one regex also keeps these messages uncompressed and out of the paste bar (`hasPrefix`), and the drawing check skips them. Each keyword gets a `switch` case, since a matched keyword with no case returns null.
- **`Alert:`** builds a `NoticeMessage` with `alert: true`.
  - `keyword` is `Alert`, `summary` is `Alert: {headline}`, and `toWire` writes `Alert:`.
  - The summary feeds notifications, the pinned row and previews.
  - A `Notice:` with `wx=` stays a notice. Colour, pin and wording go by the level in `wx=`, never by the keyword.
- **New notice fields** (every notice, as open question 3 says). Each is taken out of `extensions` only when it parses, the `LocationMessage._take` pattern, so a malformed value still shows as sent:
  - `wx`: a `WxCode`, the two-letter event plus the level letter W, A, Y or S. An unknown event code keeps its level.
  - `alertId`: 1–8 letters and digits.
  - `act`: `new` (the default), `upd`, `can` or `test`. Anything else stays an extension and reads as `new`.
  - `source` from `src=`.
  - `r=` stays in `extensions` until the map work reads it.
- **`WeatherMessage`:** a new sealed subclass for `Weather:` and `Wx:`, kept apart so a report never meets a notice's pin rules.
  - It holds `lines` (a headline is required, as for a notice), an optional `period` (`EventWhen`, a forecast's date line), and `wx`, `alertId` and `expires` as on alerts.
  - The report keys (`t`, `fl`, `dp`, `rh`, `w`, `p`, `sky`, `vis`, `cloud`, `rain`, `snow`, `hi`, `lo`, `pop`, `uv`, `aqi`, `pm25`, `ltg`, `wave`, `sst`, `tide`, `stage`, `kp`, `sfi`, `sun`, `stn`) go into an ordered `values` map as sent. They're converted only when drawn, so nothing is lost and the message round-trips.
  - `keyword` is `Weather`, and `toWire` writes `Weather:`. `Wx:` is read, never written.
  - It costs three exhaustive-switch edits, all in structured_message_card.dart: `accentsOf`, `iconFor` and `build`.
- **`expires=` with an offset:** `parseExpiry` tries `ZonedTime.parse` first, then today's local `EventWhen` shapes.
  - `expires` stays local time (`toLocal()`), so "until 4:45 PM", `isExpired`, `changesAt` and the pinned bar work as now.
  - A `zonedExpiry` flag makes `toWire` write a zoned expiry back with `ZonedTime.format` (the phone's own offset, as `LocationMessage.at` does). A notice with no offset round-trips unchanged; the test at structured_message_test.dart:512 keeps checking that.
  - `expiresAtDayEnd` becomes a field, set only when the expiry was a date alone; today it guesses from 00:00, which a zoned midnight would break. The notice composer (structured_message_dialogs.dart:1130) passes `expiresAtDayEnd: _expiryTime == null`, and its test (structured_message_dialogs_test.dart:84) gains the flag.
  - `ZonedTime` reads more forms than the proposal sends (`Z`, `-0600`, a `T`). Reading loosely is harmless, and the docs give bots the one form to send.
- **The "unknown keyword" test** at structured_message_test.dart:595 uses `Alert:`. It moves to `Bulletin:`, and `Alert:` gets tests of its own.

## 2. Updates and cancels (`lib/helpers/weather_alerts.dart`)

`WeatherAlerts.resolve(...)` is one pure function over a chat's loaded messages. It returns an `AlertState` for each message with an `id=`.

**Inputs per message:** the id, the parsed card (through `MessageFacts.of`, after a cheap check that the text contains `id=`), the stored timestamp, and the sender:
- channel: `senderName` plus `isOutgoing`;
- DM: `isOutgoing` (the other side is always the chat's contact);
- room: whether it is the server's own post.

**Same alert:** the same sender plus the same `id=`, within 48 hours (`_reactionWindow`'s span). Without an `id=` a message stands alone.

**Order:** the code already knows that stored times can't order one sender's messages (meshcore_connector.dart:15707: "re-stamped where a clock looks broken, one message and not the next"). So:
- **A cancel is final.** A trusted cancel ends that sender+id for the 48 hours, whatever the times. A later `new` or `upd` with the same id doesn't bring it back. That is how "a late original arrives already cancelled" holds.
- **Between updates**, the newest stored time wins, with ties going to the later arrival. That is the only place time orders copies.

**The table.** This is what each copy does in each chat. One test per row, in the style of dm-rules.md.

| Chat | Copy | Effect |
|---|---|---|
| DM, room server | `new` / `upd` | The newest pins; older copies read "Updated" and grey |
| DM, room server | `can` | Ends the alert; every copy reads "Cancelled {time}" and greys; unpins |
| DM, room server | `test` | Its own card reads Test and greys; never pins; doesn't touch the others |
| Room member | anything | A plain card; never pins; its `act` is ignored |
| Channel, same name | `upd` that keeps or raises (same or later end, same or higher level) | As in a DM |
| Channel, same name | `upd` that weakens (earlier end, lower level), `can`, or `test` | Can't be verified: the copy before it keeps pinning until its own end, and its card reads "Cancel from {name}, not verified" (or "Update from {name}, not verified"). The weakening copy's own card greys and never pins |
| Any chat | a `can` with no original loaded | Its own card, greyed; never pins |

**`effectiveEnd`:** a copy's `expires=`, capped at 48 hours after it was sent.

**Where it runs:** once per message list in each screen, cached on the list's identity, the way `_repliesTo` and `_newestTrax` are (channel_chat_screen.dart:2566-2596). The result goes two ways:
- into `PinCandidate` as an `alert` field, as `sosUpdatedAt` and `sosCancelled` are passed today;
- into `StructuredMessageCard` as an `AlertCardState`, as `SosCardState` is.

In chat_screen it goes through `_MessageBubble`. The room "server's own post" check is written twice today (chat_screen.dart:1343-1366 and 2117-2122); with a third use it becomes one `_isServerPost`.

**Why not at ingest, like SOS:** SOS state is written onto stored channel rows. Alerts come by DM, room and channel, so that would mean new stored fields on both tables and a migration. One pure pass needs neither and can be tested row by row.

**Known limit:** an alert pushed out of the newest 200 rows of a busy chat unpins early, as notices do today. It's written down in the docs.

## 3. Pins (`lib/widgets/pinned_messages_bar.dart`)

- **Warnings** (level W, or an `Alert:` with no `wx=`): a new bucket below SOS and above events, newest first.
- **Watches, advisories and statements** (A, Y, S): with the notices.
- **What pins:** the copy the table says pins, while `now` is before its `effectiveEnd`. Never a `can` or `test` copy, of any kind, plain notices included; today a cancel would pin next to what it cancels.
- **No usable expiry:** an alert never pins. A plain notice keeps today's rules: no 48-hour cap, and in a channel or DM it pins until dismissed.
- **Rooms:** only the server's posts pin. No alert copy, report, cancel or test takes the announcement slot. Today any server post with no expiry falls into it.
- **Ending on time:** `PinnedEntry` gains `until` (the `effectiveEnd`). `stillPinned` and `nextChange` use it, so the 48-hour cap holds while the bar stays open.
- **Dismissing:** a dismissal still stores the message id. A dismissed alert's sender+id stays dismissed across its updates, and pins again only when an update raises its level.
- **Bar size:** still at most 5 rows. The order keeps warnings on screen first.

## 4. Cards (`lib/widgets/structured_message_card.dart`)

Both reuse `_scaffold`, `_badge`, `_chip` and the `Opacity(0.6)` greying, so they look like every other card. A row rebuilds at its state's next change (`effectiveEnd`, a report going stale), like `_rebuildAt` does for notices, so a card greys on time.

- **Alert card:**
  - **Colour:** the level's accent pair, from its own hue, since every palette colour comes from the accent's hue. W is crimson (`0xFFFF80AB` dark, `0xFFC2185B` light), apart from SOS's red; A takes the Repeater share's orange (`0xFFFFB74D`, `0xFFEF6C00`); Y, S and unknown take the notice yellow.
  - **Badge icon:** the event's group (thunderstorm, tornado, flood, cyclone, snow, cold, heat, wind, fire, fog, waves, satellite), else a warning triangle.
  - **Overline:** Weather warning, Weather watch, Weather advisory, Weather statement, or Alert.
  - **Title:** the headline. Detail lines, position and mini-map as on a notice.
  - **Chips:** "Until 4:45 PM" in the phone's time; "Updated {time}", "Cancelled {time}", "Cancel from {name}, not verified", "Test", "Expired".
  - **Footer extra:** "From NWS · relayed" when `src=` is sent, else "Relayed alert". That's the proposal's "not an official warning system".
- **Report card:**
  - **Badge:** the `sky=` icon. A sun or moon only when `sun=` says it's night, else the day icon; there is no sunrise helper to guess with.
  - **Overline:** "Weather", or "Forecast · {period}".
  - **Values:** flat palette chips with their icon and value showing, like a Location card's motion chips. Not `Readout`: it uses theme colours and puts its label on a long-press, which a bubble uses for its message menu.
  - Stale reports (past `expires=`, the forecast's period, or 3 hours after sent) grey. Same sender + `id=` as a newer report: "Updated" and grey.
- **Units:** one place for every unit.
  - `LocationMessage`'s private value parsers (`_number`, `_metres`, `_metresPerSecond`) move to the shared helper and also accept the proposal's `kmh` and `ms`.
  - `GeoFormat` keeps distance, height and speed (knots included).
  - Temperature, pressure, rain and snow formatting join `GeoFormat`, and telemetry_screen.dart:519 and radio_ask_sheet.dart:134 use the temperature one.
  - A value without a known unit shows as sent, never guessed.
- **Texts:** new English strings, translated with the rest at the release.

## 5. Not in this PR

- The "Weather warnings" notification setting, and the map's `r=` circle.
- Sending weather from the app: bots send it.
- A MeteoAlarm table.

**Notifications, in this PR:** cancels, tests and reports never notify, as the proposal says: a few lines in the channel and DM notification checks. The "Weather warnings" setting comes later.

## 6. Tests

- **`structured_message_test.dart`:**
  - Each keyword and field; `Wx:` read and `Weather:` written; `hasPrefix` for Alert, Weather and Wx.
  - Offsets (`-06:00`, `+05:30`, `+05:45`); a zoned midnight isn't end of day; a zoned round trip and a plain one.
  - A malformed `wx=` kept as sent; `Alert:` and `summary`; `Bulletin:` stays plain.
- **`structured_message_dialogs_test.dart`:** the end-of-day round trip with the new flag.
- **`weather_alerts_test.dart`:** one test per table row, plus:
  - a cancel stored older than its original;
  - a cancel with no original;
  - an update after a cancel doesn't revive it;
  - the 48-hour window;
  - no `id=`.
- **`pinned_messages_bar_test.dart`:**
  - A warning sits above events; a watch pins with the notices.
  - Only the pinning copy pins; `can` and `test` copies never pin, plain notices included.
  - No expiry means no alert pin.
  - In a room, a server's report, a no-expiry `Alert:` and a cancel don't take the announcement slot.
  - `stillPinned` applies the 48-hour cap.
  - A dismissed alert stays dismissed after an update, and pins again when the level rises.
- **Units:** each unit both ways, and `LocationMessage`'s existing tests still pass.
- **Card tests** with a pinned clock: level colours and icons, every chip, greying at the cap and at 3 hours, and values in metric and imperial.
- **`structured_palette_test.dart`:** `kinds` gains the W and A notices and a `WeatherMessage`.

## 7. Docs

- **`docs/message-format.md`:**
  - A "Weather alerts and reports" section: the keywords, the keys, offsets, the table, the caps and the known limit.
  - Rule 1's type list and rule 4's required shapes gain Alert and Weather.
  - The Byte budget gains the alert lines.
  - The pinned bar's order is written down.
- **`docs/glossary.md`:** warning, watch, advisory, statement.
- **The proposal:** its status says what is built and what isn't.
- **`docs/whatsnew.md`:** at the release.

## After the build (2026-12-10)

An independent review of the built code, and a run on the emulator, changed four things; message-format.md has the result:

- **Grouping:** an alert's copies are grouped within 48 hours of its first copy, not chained copy to copy, so a cancel ends an alert for 48 hours, not for as long as a bot reuses the id.
- **Channels:** a weakening update is doubt only until a copy that keeps the alert follows it. The doubted live copy keeps its full colour (it is still in force), with the "not verified" chip. My own copies in a channel count in full, as in a DM.
- **Plain notices:** one with `act=can` or `act=test` and no `id=` greys and never pins.
- **Reports:** a `Weather:` or `Wx:` with no reading and no `id=` is plain text, so a person's "Weather: looks great" still notifies. A report's readings run across the card under its headline, and a pressure trend reads as sent ("falling").

## Risks

- **A typed "Alert: battery low"** becomes an alert card. It never pins without `expires=`, so it costs a card instead of plain text.
- **Units in the wild:** bots may leave units off. Those values show as sent.
- **A channel alert from a spoofed name** can pin a fake warning until its expiry. That's the proposal's accepted trade-off, and the table stops a spoofed copy from hiding a real one.
