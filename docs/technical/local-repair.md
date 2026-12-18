# Local repair: helping others get the rest

> **What this is:** How a phone that holds a photo, voice note or TREX sends the pieces another phone asked its sender for, in the sender's place ("Help others get the rest"): who answers, when, with which bytes, how phones stand down for each other, the area's budget, what the sender and the asker do now, and what older versions see. The rules are the owner's design of 2026-12-15, after one adversarial review, with the fresh waits and the resends the owner added on 2026-12-16 after the simulator.
>
> **Who it's for:** developers and the AI-assisted sessions working on MeshTrax, and the simulator's hooks.
>
> **Status:** built on `feat/local-repair`, with the fixes of its review (PR #557), not released. Firmware facts are from MeshCore 75b04ef.
>
> New to the terms? See the [glossary](../glossary.md).

## Why

A transfer (a photo, a voice note, a TREX) goes as up to 16 packets ([Photos: how they work](photos.md)). A receiver that lost some taps **Ask for the rest**, and until now only the sender could answer. The sender is often far away, out of range or switched off, while a phone next to the asker heard every packet. Local repair lets that phone answer.

It is off by default. On, it stays quiet unless someone asks: nothing asks by itself, and an answer never leads to another ask or answer.

## Where it lives

Every rule is in `packages/traxdtp` (pure Dart, tested with `dart test`), one place for all three kinds:

| File | What |
|---|---|
| `request.dart` | The ask's body: today's 4 bytes and 5 more (answer number, fingerprint). |
| `repair.dart` | `DtpRepairer`: who answers, the timer, standing down, going again, the area budget (`DtpRepairBudget`). |
| `rules.dart` | The asker's answer number (`askFor`) and its rest after an ask (`restAfterAsk`). |
| `sent.dart` | The sender: its own copies count 0 to 7; it answers once, with the ask's number. |
| `reassembler.dart` | `lookup` of a transfer held, whether its first copy here was the sender's own, the retry counts heard. |
| `layout.dart` | The answer numbers, 8 to 15. |

The app keeps only the radio's side, the storage, the setting and the question:

- `lib/services/channel_requests.dart`: asks heard live in the radio's raw log, with how far they came.
- `lib/services/dtp_mesh.dart`: one `DtpRepairer` per kind, the timers, the sends, the sender's answer and the asker's ask.
- `lib/connector/meshcore_connector.dart`: the raw log's route, path and transport code (`RawChannelDatagram`), whether this phone sends on the channel as an ask came, and a copy of a packet of mine that another phone sent is no longer taken for my own repeat (`_ownChannelPacketCopy`).
- `lib/services/repair_settings.dart`: the switch, whether its owner was asked, and the budget kept across restarts.
- `lib/widgets/repair_settings_tile.dart`, `lib/widgets/repair_offer.dart`: the switch in App settings → Messaging, and the one-time question.

## Answer numbers

Every packet carries a retry count in the high 4 bits of byte 3. A repeater passes on each packet once, by its bytes, so the count is what makes a copy sent again a new packet on the air. The counts are split:

- **0 to 7** are the sender's own copies (`DtpSent.copy`). After 8 it sends no more copies of its own.
- **8 to 15** are answers. The asker names one in its ask, and every phone that answers it, the sender too, sends the packets with that number. Their copies are then the same bytes, one packet to the repeaters: however many phones answer, each repeater passes each packet on once.

A receiver takes every copy as the packet it is; the count is not part of the body.

## The ask

The ask is a channel request of the kind's own ([Channel requests](channel-requests.md)), addressed to the sender, never to anyone. Its body grew from 4 bytes to 9:

```
  off  size  field
  0    1     the transfer's id
  1    1     data packets
  2    2     the packets missing, low byte first
  4    1     answer number, 8 to 15
  5    1     fingerprint index: a packet the asker holds
  6    3     fingerprint: 24-bit FNV-1a of that packet's body
```

- **The number** is the lowest of 8 to 15 not seen on any copy of the asked packets of that transfer, and not used in this phone's earlier asks for it, or in other phones' asks it overheard for it. When none is left, the one used longest ago. A number the repeaters had already passed on would go no further than the first repeater.
- **The fingerprint** is the lowest packet the asker holds. A phone that holds a transfer under the same id checks it holds the same packet, so it never answers with another transfer's bytes.
- The ask grows from one AES block to two. 1.15.0 reads the first 4 bytes and ignores the rest.

## Who answers

A phone answers an ask only when all of these hold:

1. "Help others get the rest" is on.
2. It heard the ask live, in the radio's raw log (`PUSH_CODE_LOG_RX_DATA`), which says how it came. An ask that reached the app only as a channel datagram from the radio's queue (frame 27) is never answered by a helper; the sender and the asker take it as before.
3. It is neither the asker nor the sender.
4. The ask came through at most 8 repeaters (direct and zero hop are 0).
5. It holds every packet asked for, its transfer has as many data packets as the ask says, and the fingerprint matches.
6. The first copy of that transfer it heard was one of the sender's own (count 0 to 7), less than a day ago (the kind's `keepFor`) by this phone's clock. So a transfer can't live on through answers alone.
7. Its own send mode for the channel is how the ask came: zero hop on a Nearby only channel for an ask sent zero hop; else a flood carrying the same region (the transport code checks against the region this phone's floods on that channel carry: the channel's own, or the radio's default) or none.
8. The answer fits the area's budget, and no ask of that asker was answered by this phone in the last 10 minutes.
9. When its turn comes, its own send queue is empty and the channel is not busy (the Nearby channel load over the last 5 minutes above 30%).

An ask from 1.15.0 names no number and no fingerprint. Its answers take 12 + ((request id + the asker's two prefix bytes) & 3), which every phone works out alike, and a helper answers it only for a transfer first heard less than an hour ago whose key never held another transfer. Such an asker asks again after a fixed 2 minutes (the kind's `askRest`), so a helper answers it only when its tier closes and its whole answer, resends and all, fits within that: (2 + 14(d + 1))A + packets × (gap + 6A) + 30A ≤ 2 minutes (`legacyTooFar`).

## When

A is the airtime of a full packet (165 bytes) at the radio's settings. An ask heard through d repeaters is answered

    2A + d × 14A + a random 0 to 6A

after it was heard. Each hop count has its own window, which closes when the next one opens, at (2 + 14(d + 1))A: a phone whose first packet hasn't gone to the radio by then gives up. So the nearest phones go first, and a phone further away hears them and stands down.

| Preset | Tier 0 | Tier 1 | Tier 2 | Tier 8 |
|---|---|---|---|---|
| SF7, 62.5 kHz (A about 0.59 s) | 1.2 to 4.7 s | 9.4 to 13.0 s | 17.7 to 21.2 s | 67 to 71 s |
| SF11, 250 kHz | 3 to 12 s | 24 to 33 s | 45 to 54 s | 171 to 180 s |

The packets go in ascending order. Each after the first goes the kind's gap (a photo's flood gap is about 16 s on SF7, 62.5 kHz) and a fresh random 0 to 6A after the one before went, drawn anew for each packet (`DtpRepairTiming.after`). They go with no retry of the radio's, no wait for a repeater and no observer, behind any group of this phone's still going, never ahead, on the channel the ask came on, found by its identity (a slot edited or moved meanwhile, the repair stops). A packet counts as gone once the radio says it has it; one the radio refused counts nowhere.

A packet that comes due while the radio hears others (the app's wait for quiet air would hold it: 3 s since the last packet others sent was heard, or the wait after a flooded message; the packet then takes its turn in the app's line to the air, as bulk, behind its own DMs and posts) is not handed to the radio yet. It waits until the air is quiet, then a fresh random 0 to 6A (`DtpRepairTiming.afterQuiet`), and the repair is asked again: by then a copy heard from another phone stands it down as usual, and air heard meanwhile starts the wait over. Left to the radio's own wait, it would go the moment the air went quiet, together with every phone that heard the same packet. Simulator, 2026-12-17 (LR9): two helpers in one tier whose waits ended 0.7 s apart both held for quiet air after the same packet and went 18 ms apart, twice; the repeater between them heard neither. The first packet must still go before its tier closes, and nothing after the asker's rest.

A repair ends when the asker's rest after the ask is over (below; 2 minutes for a 1.15.0 asker): no packet goes from then on, nor goes again, however long it waited behind this phone's own sending or with the app asleep (`overdue`), since by then the asker may ask again.

## Going again

Phones at the same hop count that can't hear each other, say three phones by one repeater out of each other's range, each draw their start in the same 6A. When two draws land under an airtime apart, their copies collide at the repeater and it passes neither on. Had each then sent its next packet exactly the gap after its last, they would collide again on every packet, and the asker would get nothing: the simulator's model (equal signals, no capture) gave the asker nothing 14 to 47% of the time with 2 to 8 such phones. Nothing flooded twice; the answer just never arrived. So:

- **A fresh wait for each packet** (above) pulls two such phones apart after their first packet.
- **A packet no repeater is heard passing on goes again.** After a packet went (the radio took it, at t), the phone listens for a copy of it passed on by a repeater: the same transfer, packet and answer number, through 1 repeater or more. A copy straight from a phone (no repeater) is another phone's own send, not this one passed on. None heard by t + 6A (its own airtime, then 5 of listening), it goes again then, after a random 0 to 6A. None heard by 6A after that resend went, it goes a second time, after a random 0 to 12A. Then no more. A copy passed on, heard at any time, means the packet flooded: it goes no more (`[Repair] echo`).
- The resends are the same bytes, the same answer number: to a repeater that passed the packet on already they are the packet it knows, and it drops them.
- **None on a Nearby only channel**: no repeater passes zero-hop answers on, so there is nothing to listen for.
- None goes from the asker's rest's end on, and none once 2 minutes have passed since the packet first went (`holdDown`): the repeaters (a ring of 160 packets, about 2 minutes on a busy mesh) may no longer know it, and it would flood again. Normally the resends are over within 30A of the packet, well inside that; only very slow radio settings (an airtime over 4 seconds) reach it.
- Resends and later packets go as each is due, the soonest first. A repair is done once nothing is left to send and every packet it sent was heard passed on or went again as often as it may. Stopping it (the app, the setting turned off, a newer ask that replaces it, `overdue`) drops its resends too.
- A resend is the same packet in the area's budget: it counts nothing more, as its packet's count covers it (below). The 10 minutes' mark on its asker stays from the first packet that went.

## Standing down

- **A packet heard since the ask** (any copy, from any phone) is not sent. The check runs again just before each packet goes to the radio, after the app's wait for a quiet channel.
- **A packet sent and heard passed on by a repeater** goes no more (Going again, above).
- **Hearing another phone's answer** pushes this phone's remaining packets back by (packets left) × (gap + 6A + 8 s + 3A), the 6A being the most another phone's fresh random wait adds to each packet, plus its own tier's time again if it hadn't started, so the nearest still goes first. Whatever is still unheard after that goes, its window no longer applying (but never after the asker's rest), so a helper that stalls is covered.
- **Hold-down:** a packet sent or heard in an answer is not sent again for 2 minutes.
- **A newer ask** for the same transfer that this phone answers replaces the older one's repair: never two answers in flight for one transfer. One it doesn't answer leaves the older repair be.
- **The setting turned off** stops every repair under way; what the budget counted stays.

## The area's budget

At most 15 answer packets in any 10 minutes, counted from every answer copy heard: any kind, from any phone, this one's included. A packet is known by kind, sender, transfer, packet and answer number.

- **An answer counts from its ask.** Every phone that hears an ask live counts its whole answer at once, setting on or off, the sender too: each packet asked for, with the ask's number. So every phone counts the same packets, and an answer under way is counted whole, not packet by packet as it goes. The answer's copies, from whichever phones send them, are that count until the asker's rest after the ask is over. A repair also counts the packets it has left as it starts.
- **A packet counts once per flood.** Copies of it within 2 minutes of its count are that flood: the repeaters (a ring of 160 packets, about 2 minutes on a busy mesh) still know it. A copy after that is a new flood, and counts again. For an answer counted from its ask, the 2 minutes run from its first copy.
- **Each count lasts 10 minutes.** A count dated more than a minute after the phone's clock (the clock stepped back) is dropped as the budget is read and used.
- **A whole answer must fit** before a phone starts it, heard or at its turn: the counts in the window, and those of its packets no count covers. Its own count from the ask is not counted twice.

The budget is one for all three kinds and outlives a restart of the app (`local_repair_budget` in the app's preferences): written at once after this phone's own answers, a moment after others', and as the app goes to the background.

So however many phones have the setting on, the mesh carries at most 15 answer packets per 10 minutes in an area.

## The sender

- It still gathers the asks for a transfer for 10 seconds.
- It takes an ask once: the same request (asker and request id) read again later from the radio's queue is not a new ask (`DtpSent.took`, kept with the transfer). The app also takes a request's live copy and its copy from the queue as one for 10 minutes.
- A packet heard in another phone's answer since it was asked for doesn't go, and counts as answered for the next 2 minutes.
- Each packet goes **once**, with the ask's number: no retries, no wait for a repeat. The sender can't tell an answer lost from one the repeaters dropped as one they had passed on already (the helper's identical copy), and an answer counted on would be a second flood through the whole mesh.
- Its own answers count in the area's budget, once the radio has them. As they go once, the chat stops listening for them then; a repeater's copy of one heard later still reaches the transfer's row (its repeats, the Delivered tick) and counts as a repeater hearing this radio, as a copy of its own packets does.
- Its own copies count 0 to 7. **Send again** (TREX, voice notes) is offered only while every packet has one left: with none, a packet would send nothing.
- A copy of one of its packets that it never sent (another phone's answer) used to be taken for its own repeat while that packet waited for one. Now the copy must be one this radio sent, byte for byte; any other goes on to the transfer's record.

## The asker

- Its ask names an answer number and a fingerprint (above). It holds none of the packets it asks for, so the numbers it avoids are those heard on a copy of any packet of the transfer, and those its own and others' asks for it named; these are kept with the transfer across a restart.
- After an ask it rests until the farthest helpers have had their turn and their resends: max(2 minutes, (8 + 14 × 8)A + packets asked × (gap + 6A) + 30A), each packet's gap and fresh wait, and 30A for the last one's two resends (2 × 6A of listening, and up to 6A and 12A of waiting; `DtpRepairTiming.answer`). For one packet asked, on SF8, 62.5 kHz that is about 3.2 minutes, on SF11, 250 kHz about 4.6; on the US preset (SF7, 62.5 kHz) still 2. Others' asks it overheard rest as long.

## The setting and the question

App settings → Messaging → **Help others get the rest**: "When someone is missing part of a photo, voice note or TREX you got, your phone can send it to them. The phone closest to them goes first." Off by default, on every platform (all of them hold TREX).

The first time an ask comes that this phone could have answered were the setting on, the app asks once, as a centred question: **Help others get the rest?**, with Not now and Turn on. It waits until the app is in front with its main screen or a chat open and nothing over it: no dialog, sheet or recording, nor a full-screen page such as the camera or the photo editor. In front, it looks again every 2 seconds; away, it looks again when the app comes back. If the ask's turn passes first (its tier's window closes), the question waits for the next ask this phone could answer, so "just asked" stays true. Showing it counts as asked, whatever the answer; touching the switch does too. Turn on answers that ask as well, if its turn hasn't passed.

## Guarantees

- Nothing asks by itself; answers never trigger asks or answers.
- While every answer's bytes are the same, each asked packet floods the mesh once per ask. A helper's resends don't change that: they are the same bytes, which the repeaters drop once they passed them on, and they stop 2 minutes after the packet first went, while the repeaters still know it. A 1.15.0 sender answers as a channel text goes (retries, and one more send after a single repeater), each copy with a new count: one or more extra floods per packet.
- A helper sends a packet at most twice more, and only when it heard no repeater pass it on; never on a Nearby only channel.
- At most 15 answer packets per 10 minutes in an area, whatever the number of helpers.
- Only transfers first heard as the sender's own, within a day, are answered.
- Two helpers in the same tier may both send: that costs local airtime, not a second flood, as the repeaters pass the same packet on once. When their copies collide at a repeater, the resends give the packet another chance.

## Older versions

- **A 1.15.0 asker** sends the 4-byte body: helpers answer with the formula above, only for transfers first heard within the hour, and only when their answer is done within its 2-minute rest.
- **A 1.15.0 receiver** takes an answer as the packet it is: it reads the first 4 bytes of an ask and ignores the count.
- **A 1.15.0 sender** answers as it did, counting its copies on to 15. Its copies of 8 and more look like answers here: they count in the budget, and a transfer first heard from such a copy is not answered for.
- **1.15.0 never helps.**

## The log

Every decision goes in the app's debug log under the **Repair** tag, one line each, `key=value` (a transfer is its sender's prefix and id in hex, `beef/3a`; packets are indexes from 0):

| Line | When |
|---|---|
| `ask kind= key= asker= req= packets= number= hops= live= mode=match\|differs` | An ask of another phone's heard. |
| `repair kind= key= asker= packets= number= start_ms= close_ms= end_ms=` | This phone will answer it. |
| `no repair kind= key= asker= why=` | It won't, and why (`DtpNoRepair`); with the setting off, `why=off would=` says what it would have done. |
| `offer kind= key=` | The question waits to be put. |
| `replaced kind= key=` | A newer ask stopped the older repair. |
| `wait kind= key= ms= left=` | Waiting for its turn, or after another phone's answer. |
| `quiet wait kind= key= index= ms=` | A packet due while the radio hears others: it waits for quiet air and a fresh random wait. |
| `send kind= key= index= number= budget=` | A packet went: the radio has it. |
| `resend kind= key= index= number= try=1\|2 budget=` | A packet went again, no repeater heard passing it on: the radio has it. |
| `echo kind= key= index=` | A packet this phone sent was first heard passed on by a repeater: it goes no more. |
| `failed kind= key= index=: why` | The radio refused it, or the ask's channel is gone. |
| `skip kind= key= index= heard= left=` | A packet heard from another phone: not sent. |
| `done kind= key= sent= skipped=`, `stop kind= key= why= sent=` | The repair ended. |
| `budget used=n/15 kind= key= index= number=` | An answer copy newly counted. |
| `sender answer kind= key= packets= numbers= skipped=`, `sender send ...`, `sender heard ...` | The sender's side. |
| `asker ask kind= key= packets= number= fingerprint=` | This phone asked. |
