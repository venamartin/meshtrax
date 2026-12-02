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
| Listening for the pass-on | After a routed send the app listens for the first repeater passing the packet on. Not heard: the same packet goes out once more. A repeater that did pass it on ignores the copy |
| A silent try does not count | Not heard the second time either: the try is given back and the message waits. Pathfinder is told that repeater did not hear this radio |
| Waiting | A waiting message goes again when a repeater is heard hearing this radio: an echo of my own packet, a pass-on, or an answer to a Discover call. While it waits the radio asks who hears it, once a minute at most |
| The wait limit | A message that has waited this long fails, so later messages to the contact can go. A setting, "Wait for a repeater", 1 hour by default |
| A flood nobody echoed | Sent again at once, up to twice, when a repeater was heard in the last minute. Otherwise it waits like a silent try. With no repeater heard for 10 minutes it does not wait: it uses its tries |
| Three tries with no answer | After three routed tries in a row to one contact got no ACK, the next messages try only the best route before the flood, for an hour or until a routed try is answered |
| The last try | To a contact on MeshTrax, when no try got a MeshTrax ACK, the last try goes as a standard DM, which their radio keeps |
| A late ACK | An ACK up to 5 minutes after "Failed" still marks the message delivered |
| A Discover before the first try | When no repeater that may start a route has proved it hears this radio, one Discover call goes out first and the try waits 5 seconds for the answers. At most one automatic call in 10 minutes |

## 3. The answer: the ACK of a DM that came in

These rules are for a MeshTrax DM. A standard DM is answered by the radio itself, and by the phone as in [section 4](#4-who-runs-meshtrax).

| DM came | The ACK goes |
|---|---|
| Routed, version 0 | At once, by the way the DM came, turned round, when that way ends at a repeater on their list or they sent none. Heard straight from the sender before its repeater passed it on: after that pass-on is heard, 2 seconds at most, so the ACK does not land on the repeat |
| Routed, version 1 | The same, but it carries no way: by a route that ends at a repeater on their list, the best first |
| As a flood, first time | After 2 seconds, by the way of the copy heard best, turned round, when that way ends at a repeater on their list or they sent none. Otherwise by a route that ends at their best |
| As a flood again (the same message) | By flood: the routed ACK before it did not arrive |
| With a route the user pinned, or Pathfinder off | By the radio's stored route |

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
| The user's Standard button | A MeshTrax ACK for a standard DM leaves it as it is. A MeshTrax DM from the contact, or the button, brings MeshTrax back |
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
| MeshTrax DM | The text, packed; number, try, time; "your ACK arrived"; the repeaters I hear best; the route it is sent on, whole up to 4 repeaters, else its first 2 and last 2 | The text, packed; number, try, time; "your ACK arrived"; the repeaters I hear best |
| MeshTrax ACK | Number, try, the tries that arrived, how well the DM was heard; the repeaters I hear best; the way the DM came; the route it is sent on | Number, try, the tries that arrived, how well the DM was heard; the repeaters I hear best; for a DM that came by flood, the way it came, whole up to 4 repeaters, else its first 2 and last 2 |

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
| Wait for the pass-on before the ACK of a routed DM heard before it | 2 seconds at most | `TimeoutHelper.passOnAnswerWaitMs` |
| Asking who hears this radio, while a message waits | once a minute | `MessageRetryService.askPace` |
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
| Who runs MeshTrax, the two versions, the MeshTrax ACK for a standard DM, what each packet carries | `test/connector/meshtrax_dm_send_test.dart`, `meshtrax_dm_receive_test.dart`, `packages/traxproto/test/direct_message_test.dart` |
| The list each phone sends | `test/services/path_graph_service_place_test.dart` |
| A silent try, waiting, the wait limit | `test/services/retry_pass_on_test.dart`, `retry_wait_limit_test.dart` |
| The ACK of a DM | `test/connector/meshtrax_dm_receive_test.dart` |
| Discover calls | `test/services/path_graph_service_discover_test.dart` |

A replay of a drive's recordings through the chooser is in `test/tools/pathfinder_replay_test.dart`. It compares two versions of the chooser on the same evidence and prints totals.
