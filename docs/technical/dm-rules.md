# Direct message rules

> **What this is:** Every rule MeshTrax follows to get a direct message (DM) to a contact and its answer back, in one place. The rules live in three parts of the code: Pathfinder chooses the route, the retry service decides the tries, and the connector answers a DM that came in.
>
> **Who it's for:** developers working on MeshTrax.
>
> **Status:** built on 2026-12-01; tested on a bench off the mesh frequency, not yet on a drive. The numbers are first values; a drive decides them. The plain-language page is [Pathfinder](../pathfinder.md).
>
> New to the terms? See the [glossary](../glossary.md).

## The three parts

| Part | Decides | Code |
|---|---|---|
| The chooser | Which way a try goes: direct, a route, or a flood | `PathGraph.findPath` and `findRoutes` in `packages/path_graph/lib/src/api.dart` |
| The tries | How many tries a message gets, when a try is over, when it waits | `lib/services/message_retry_service.dart`, `planAttempts` in `lib/models/path_selection.dart` |
| The answer | How the ACK of a DM that came in goes back, and who is known to run MeshTrax | `_meshTraxDmHeard`, `_sendMeshTraxAck`, `_meshTraxHello` and `_meshTraxAckHeard` in `lib/connector/meshcore_connector.dart` |

A rule belongs to one part. A change to a rule is made in that part and in this page.

## 1. The chooser: which way

For each try the first rule that applies decides.

| # | Rule | When | Then |
|---|---|---|---|
| 1 | Direct | The contact was heard with no repeater between us in the last 30 minutes (a zero-hop advert counts), and no direct send has failed since | No repeater |
| 2 | Way back left behind | The contact's own radio answers (standard firmware, or a room), and the repeater its way back ends at has not been heard for 10 minutes while other repeaters are heard | Flood, so their radio learns the new way back. A room gets a flooded login first |
| 3 | Their own word | A packet of theirs came in, or a flood of mine reached them, in the last 10 minutes | The way that packet came, turned round. Of a flood's copies, the one heard best. It leads until a send on it fails |
| 4 | Graph route | Otherwise, when Pathfinder knows repeaters on both sides | The best route from a repeater that may start it to a repeater of theirs, in the orders below |
| 5 | Flood | Nothing above gives a route | Flood |

Rule 2 never applies to a contact on MeshTrax: their phone picks the way back itself. It also does not apply while nothing is known of their way back. The app asks for no position; a move is read from the radio alone.

### Where a route may start

A repeater is one this radio is **heard from now** when it was heard, or proved it hears this radio, in the last 2 minutes. One that has proved it hears this radio stays so for 10 minutes after it was last heard.

- While there is any such repeater, a route starts at one of them and nowhere else.
- With none, a route starts at any repeater that has proved it hears this radio.

"Proved" means a delivered send, a packet heard being passed on, an echo of a flood of mine, a trace, or an answer to a Discover call.

They are tried in this order, a later group only when the earlier ones give no route:

1. proved, and heard in the last 2 minutes;
2. proved, and heard in the last 10 minutes;
3. only heard;
4. any that has failed a send of mine since it last proved itself.

### Where a route may end

A repeater of theirs is one their phone said it hears best, one a send of mine was delivered through, or one heard carrying their packets. They are tried in this order:

1. the repeaters their phone said it hears best, on its latest MeshTrax DM or ACK in the last 30 minutes: the best first, one at a time;
2. delivered through, or named by their phone before;
3. only heard carrying their packets, the newest heard first, one at a time;
4. seen only passing their newest packet on (it did not hear them itself);
5. any that has failed a send since its last delivery.

Each try of a message ends at another repeater of theirs, or goes another way to one already tried.

**Two chances.** Among the routes to one end, one whose repeater before it is also on their list goes first, when it is rated at least 90% as likely to arrive as the best, both chances counted. Their phone opens a MeshTrax packet from any repeater on its route it hears, not only the last, so it may hear it at that repeater, or else at the end.

**Their own word and their list.** While their list is fresh (rule 1 above), rule 3 of the chooser leads only with a way that ends at a repeater on it.

### The log line

Every choice writes one line, tag `PathGraph`:

```
way to NAME: choice[direct | their-word | graph | flood] the route: why; then the next routes
```

The same answer is written once, not on every ask.

## 2. The tries: how many, and when one is over

| Rule | What happens |
|---|---|
| The ladder | With Pathfinder: the best route, the best route again when it is rated likely to work, the next route, then floods. The number of tries is the Max Message Retries setting. The last two tries are floods (one, with three tries or fewer) |
| One try, one packet | Every copy of a try is the same bytes, and only a new try is a new packet. The radio builds a standard DM's copies the same; the app keeps each MeshTrax DM try's packet and sends that again. A repeater that has passed a packet on drops the same packet unsent, so a copy costs the mesh nothing |
| Listening for the pass-on | After a routed send the app listens for the first repeater passing the packet on, for as long as that packet takes (its own size, a MeshTrax DM's or a standard DM's). Not heard: the same packet goes out once more |
| Timers guess, what is heard decides | A watch that runs out only guesses. Whether a try was carried is settled when its ACK wait ends. A pass-on or echo heard later than its watch allowed counts in full, and the ACK wait starts again from it (field, 2026-12-01: a pass-on 0.23 s late cost a DM 36 s) |
| A silent try does not count | Not heard passing either copy on, and no ACK by the end of its ACK wait: the try is given back and the message waits. Only then is Pathfinder told that repeater did not hear this radio, and only then does the radio ask which repeaters hear it, never while an ACK could still be on its way back |
| Waiting | A waiting message goes again when a repeater is heard hearing this radio: an echo of my own packet, a pass-on, a copy of a photo packet of mine, or an answer to a Discover call. While it waits the radio asks who hears it, once a minute at most, on one clock with a photo waiting the same way ([photos](photos.md)) |
| The wait limit | A message that has waited this long fails, so later messages to the contact can go. A setting, "Wait for a repeater", 1 hour by default |
| A flood nobody echoed | Sent again at once as the same packet, up to twice, when a repeater was heard in the last minute. Otherwise, with no echo and no ACK by the end of its ACK wait, it waits like a silent try. With no repeater heard for 10 minutes it does not wait: it uses its tries |
| Three tries with no answer | After three routed tries in a row to one contact got no ACK, the next messages try only the best route before the flood, for an hour or until a routed try is answered |
| The last try | To a contact on MeshTrax, when no try got a MeshTrax ACK, the last try goes as a standard DM, which their radio keeps |
| Their MeshTrax not running | When their radio answers that standard DM and their phone answered none of the MeshTrax tries (version 0; after version-1 tries, version 0 gets its turn first, as a 1.12.1 app drops version 1 unread), their radio is on and their MeshTrax is not running. DMs to them then go as standard DMs from the first try, and the message box shows "Standard", until their phone sends a MeshTrax DM or ACK (1.12.2 sends one back for a standard DM of mine, once a minute at most), the user taps the button, or an hour has passed (field, 2026-12-02: three DMs took a minute each, the standard DM answered in under a second). A MeshTrax packet of theirs before their radio's ACK decides nothing |
| A late ACK | An ACK up to 5 minutes after "Failed" still marks the message delivered |
| A Discover before the first try | When no repeater that may start a route has proved it hears this radio, one Discover call goes out first and the try waits 5 seconds for the answers. At most one automatic call in 10 minutes |

## 3. The answer: the ACK of a DM that came in

These rules are for a MeshTrax DM. A standard DM is answered by the radio itself, and by the phone as in [section 4](#4-who-runs-meshtrax).

| DM came | The ACK goes |
|---|---|
| Routed, version 0 | At once, by the way the DM came, turned round, when that way ends at a repeater on their list or they sent none. Heard straight from the sender before its repeater passed it on: after that pass-on is heard, 2 seconds at most, so the ACK does not land on the repeat |
| Routed, version 1 | The same, but it carries no way: by a route that ends at a repeater on their list, the best first |
| As a flood | By flood, after 2 seconds, so the DM's own copies have passed. It says the way of the copy heard best. A routed ACK back along the flood's way needs every link of it: 2 of 16 arrived in the field (2026-11-30), and in the route study (2026-12-04) a DM's first flood answered so delivered 3 times in 48, answered by flood 32 in 53. MeshCore answers its own flooded DMs by flood too |
| With a route the user pinned, or Pathfinder off | By the radio's stored route |
| Not heard passed on | An ACK is listened for, as a DM is: a routed one for its first repeater's copy, when this phone has heard that repeater lately; a flooded one for any repeater's copy, while this phone has heard a repeater lately (about 10 seconds). Not heard: the same packet goes once more, and no more. One lost ACK costs the sender a whole try, and for a flooded DM another flood of it. The MeshTrax ACK for a standard DM ([section 4](#4-who-runs-meshtrax)) is listened for the same way |
| No ACK reached them, and this phone sends them a DM | The DM says it: every version-1 MeshTrax DM names the last DM of theirs this phone got, and the tries of it that arrived, for 15 minutes after it arrived. Their phone takes that DM as delivered, as a late ACK would say, a DM it had given up as failed included. The newest try named stands for the delivery; Pathfinder is told each earlier one arrived, as an ACK's list of tries tells it. A DM already answered, or one sent before their app started, is left as it is (owner, 2026-12-06: "a free way to get an extra ACK out") |

The DM's list reaches Pathfinder before its ACK's route is chosen.

## 4. Who runs MeshTrax

There are four kinds of DM traffic: a standard DM, a MeshTrax DM (binary), a standard ACK, and a MeshTrax ACK (binary).

| Rule | What happens |
|---|---|
| The first DM | A DM to a contact not known to run MeshTrax goes as a standard DM. A MeshTrax DM goes only to a contact known to run MeshTrax |
| How a phone learns | Only from a MeshTrax DM or a MeshTrax ACK from that contact. A standard DM teaches nothing |
| A standard DM comes in | The radio sends its standard ACK. The phone also sends back a MeshTrax ACK that answers no message (number 0), so the sender's phone learns this one runs MeshTrax. It always goes as version 0 with the bit, which both versions read (a radio may be used from a 1.12.1 app and a 1.12.2 one). How often, by who sent the standard DM: |
| — on 1.12.2 | At most once a minute |
| — on 1.12.1, and has sent this phone a MeshTrax DM or a numbered MeshTrax ACK | Never: they know this phone runs MeshTrax, so their standard DM is their Standard button or a last try, and 1.12.1 takes any MeshTrax ACK as "MeshTrax again", which would undo that button. A contact known before 1.12.2 counts as one of these, as 1.12.1 itself answers no contact it knows |
| — anyone else | Most run a stock app: once, again after 10 minutes, then at most once an hour |
| The first one goes by flood | The first MeshTrax ACK for a standard DM, since the app started, to a contact not known to know this phone runs MeshTrax, goes by flood: it is the packet that teaches them, and a routed one needs the way back to work in both directions. Every later one is routed |
| It is listened for | As every MeshTrax ACK is ([section 3](#3-the-answer-the-ack-of-a-dm-that-came-in)): not heard passed on, the same packet goes once more, and no more. It is the only packet that tells their phone this one runs MeshTrax: lost, both phones stay on standard DMs. Simulator, 2026-12-05 to 07: the first one arrived 31 of 58 times, and in 9 of 42 runs neither phone's did |
| The user's Standard button | A MeshTrax ACK for a standard DM leaves it as it is. A MeshTrax DM from the contact, or the button, brings MeshTrax back |
| Standard while their MeshTrax is not running | Set by itself ([section 2](#2-the-tries-how-many-and-when-one-is-over)), and shown as the same button. Any MeshTrax DM or ACK from them brings MeshTrax back, the MeshTrax ACK for a standard DM included: it says their phone runs now. A contact on 1.12.1 sends none for a standard DM from a phone it knows, so it ends after an hour by itself (VERSION 0), and the next message tries MeshTrax again |
| Never on 1-byte codes | A radio that writes 1-byte repeater codes sends no MeshTrax DM or ACK |

### Two versions: 1.12.1 and 1.12.2

The first byte of every MeshTrax DM and MeshTrax ACK holds the version (top 3 bits), the side bit, and 4 spare bits. 1.12.1 reads version 0 only: it skips a packet of any other version unread, and ignores the spare bits.

| Rule | What happens |
|---|---|
| Version 1 | Written and read by 1.12.2 and later only |
| The "I read version 1" bit | The lowest spare bit (`0x01`), set on every version-0 packet 1.12.2 sends. 1.12.1 ignores it |
| Which version a contact gets | Version 1 to a contact whose last MeshTrax packet was version 1 or carried the bit. Version 0 with the bit to everyone else: contacts on 1.12.1, and contacts not heard from yet, the MeshTrax ACK for a standard DM included |
| What 1.12.2 reads | Both versions. Each MeshTrax packet from a contact sets the version they get next |
| No list, no version 1 | A phone with no list of the repeaters it hears best (Pathfinder off, or none heard) sends a 1.12.2 contact a standard DM, and the radios' own ACKs do the rest (owner, 2026-12-01). To a 1.12.1 contact it still sends version 0, which carries the route |
| Back to version 0 | When every MeshTrax try of a message to a version-1 contact went unanswered and the last try goes as a standard DM, the contact goes back to version 0 until their next packet says otherwise: their radio may be in use from a 1.12.1 app, which drops version 1 unread |
| Kept across restarts | Contacts known to read version 1, in the pref `meshtrax_v1_contacts`. A contact learned on 1.12.1 starts at version 0 |
| Going away | Version 0 and the bit go once everyone is on 1.12.2 or later. Their code is marked `VERSION 0` |

### What each packet carries

Every MeshTrax DM and MeshTrax ACK, in both versions, carries **the repeaters its sender hears best**: up to 3 heard in the last 30 minutes, the best first, each its code and one byte of signal. One heard at -18 dB or below, which Pathfinder rates useless, is left off. It is the end of every route to the sender, and only the sender knows it.

No packet carries **the repeaters that hear its sender**. Each phone keeps that itself, from hearing its own packets passed on.

| Packet | Version 0 (to 1.12.1) | Version 1 |
|---|---|---|
| MeshTrax DM | The text, packed; number, try, time; "your ACK arrived"; the repeaters I hear best; the route it is sent on, whole up to 4 repeaters, else its first 2 and last 2 | The text, packed; number, try, time; "your ACK arrived"; "your DM arrived" (its number and its tries that arrived); the repeaters I hear best |
| MeshTrax ACK | Number, try, the tries that arrived, how well the DM was heard; the repeaters I hear best; the way the DM came; the route it is sent on | Number, try, the tries that arrived, how well the DM was heard; the repeaters I hear best; for a DM that came by flood, the way it came, whole up to 4 repeaters, else its first 2 and last 2 |

"Your DM arrived" is 7 bytes: the full number of their DM, so it can never be taken for another, and one bit for each try. The sealed part of a packet grows 16 bytes at a time, so about 7 DMs in 16 are a block longer for it. It gives way only to a text at the message box's limit, after "your ACK arrived" and all but the best repeater have. 1.12.2 and 1.13.0 skip it unread.

A flooded MeshTrax DM gets no path reply from the radio, so the way it came, on its ACK, is the only way its sender learns the way its flood took (owner, 2026-12-01: kept for floods).

A routed version-1 packet carries no route. Its receiver learns nothing of the repeaters it passed, and never takes a copy with no hops left as one that came with no repeater between. A copy heard with hops still to go is still answered after the pass-on, as in section 3: that needs only the hops left on the copy. 1.12.1 needs the route copy: without it, a routed packet with no hops left looks to it as if it came with no repeater between.

## The numbers

| Number | Value | Where |
|---|---|---|
| Direct counts for | 30 minutes | `PathGraphConfig.directFreshMinutes` |
| Heard from now | 2 minutes | `PathGraphConfig.heardNowMinutes` |
| A proved repeater stays a start for | 10 minutes | `PathGraphConfig.provenStartMinutes` |
| Their own word leads for | 10 minutes | `PathGraphConfig.liveRouteMinutes` |
| Copies of one packet come within | 3 seconds | `PathGraph._copiesWithinMs` |
| Wait before the ACK of a flooded DM | 2 seconds | `TimeoutHelper.floodAnswerWaitMs` |
| A late ACK still counts, and a DM names the DM of theirs that arrived, for | 15 minutes | `TimeoutHelper.lateAckWindow` |
| Wait for the pass-on before the ACK of a routed DM heard before it | 2 seconds at most | `TimeoutHelper.passOnAnswerWaitMs` |
| Listening for the first repeater's pass-on, of a DM or an ACK | the packet's airtime x 3.5, and 1 second | `TimeoutHelper.passOnWaitMs` |
| Between a silent try and its next send | 30 seconds, from the end of its ACK wait | `MessageRetryService.repeaterCooldownMs` |
| Standard DMs while their MeshTrax does not answer, at most | 1 hour | `MeshCoreConnector.meshTraxNotAnsweringFor` |
| Asking who hears this radio, while a message or a photo waits | once a minute | `MessageRetryService.askPace` |
| Wait limit | 1 hour (a setting) | `AppSettings.messageWaitLimitMinutes` |
| Automatic Discover calls | one in 10 minutes | `PathGraphService.autoDiscoverEvery` |
| MeshTrax ACK for a standard DM, contact known to run MeshTrax | once a minute at most | `MeshCoreConnector.meshTraxKnownAckGap` |
| MeshTrax ACK for a standard DM, anyone else | 10 minutes, then an hour | `MeshCoreConnector.meshTraxHelloGap` |
| Repeaters a phone says it hears best | 3 at most, heard in the last 30 minutes, above -18 dB | `PathGraphService._endsPerList`, `_heardNow`; `PathGraphConfig.snrZeroQualityDb` |
| Their list leads for | 30 minutes | `PathGraphConfig.theirBestMinutes` |
| Two chances, at least | 90% of the best route's chance | `PathGraphConfig.twoChancesShare` |

## What decides nothing

- **The radio's position.** The area table (which repeaters heard this radio in each area of about 500 m) is still recorded and shown on the Pathfinder screen. No route depends on it.
- **How loud a repeater is heard.** It rates a link; it does not make a repeater a start ahead of one that has proved itself.

## Tests

| Rule | Test file |
|---|---|
| Where a route starts, their own word | `packages/path_graph/test/start_tiers_test.dart` |
| Way back left behind | `packages/path_graph/test/way_back_left_behind_test.dart` |
| Where a route ends | `packages/path_graph/test/doorstep_ladder_test.dart`, `contact_gate_test.dart` |
| Their best repeaters first, their own word, two chances | `packages/path_graph/test/their_best_test.dart` |
| Who runs MeshTrax, the two versions, the MeshTrax ACK for a standard DM, standard while their MeshTrax is not running, what each packet carries | `test/connector/meshtrax_dm_send_test.dart`, `meshtrax_dm_receive_test.dart`, `packages/traxproto/test/direct_message_test.dart` |
| The list each phone sends | `test/services/path_graph_service_place_test.dart` |
| One try, one packet; a silent try, heard late, waiting, the wait limit | `test/services/retry_pass_on_test.dart`, `retry_liveness_test.dart`, `retry_wait_limit_test.dart`, `test/connector/meshtrax_dm_send_test.dart` |
| The ACK of a DM, and its second copy | `test/connector/meshtrax_dm_receive_test.dart` |
| The MeshTrax ACK for a standard DM, and its second copy | `test/connector/meshtrax_dm_send_test.dart` |
| A DM says which DM of theirs arrived | `test/connector/meshtrax_dm_send_test.dart`, `packages/traxproto/test/direct_message_test.dart` |
| Discover calls | `test/services/path_graph_service_discover_test.dart` |

A replay of a drive's recordings through the chooser is in `test/tools/pathfinder_replay_test.dart`. It compares two versions of the chooser on the same evidence and prints totals.
