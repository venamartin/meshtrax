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
| The answer | How the ACK of a DM that came in goes back | `_meshTraxDmHeard` and `_sendMeshTraxAck` in `lib/connector/meshcore_connector.dart` |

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

A repeater of theirs is one a send of mine was delivered through, one their phone said it hears, or one heard carrying their packets. They are tried in this order:

1. delivered through, or named by their phone;
2. only heard carrying their packets, the newest heard first, one at a time;
3. seen only passing their newest packet on (it did not hear them itself);
4. any that has failed a send since its last delivery.

Each try of a message ends at another repeater of theirs, or goes another way to one already tried.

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
| Waiting | A waiting message goes again when a repeater is heard hearing this radio: an echo of my own packet, a pass-on, a copy of a photo packet of mine, or an answer to a Discover call. While it waits the radio asks who hears it, once a minute at most, on one clock with a photo waiting the same way ([photos](photos.md)) |
| The wait limit | A message that has waited this long fails, so later messages to the contact can go. A setting, "Wait for a repeater", 1 hour by default |
| A flood nobody echoed | Sent again at once, up to twice, when a repeater was heard in the last minute. Otherwise it waits like a silent try. With no repeater heard for 10 minutes it does not wait: it uses its tries |
| Three tries with no answer | After three routed tries in a row to one contact got no ACK, the next messages try only the best route before the flood, for an hour or until a routed try is answered |
| The last try | To a contact on MeshTrax, when no try got a MeshTrax ACK, the last try goes as a standard DM, which their radio keeps |
| A late ACK | An ACK up to 5 minutes after "Failed" still marks the message delivered |
| A Discover before the first try | When no repeater that may start a route has proved it hears this radio, one Discover call goes out first and the try waits 5 seconds for the answers. At most one automatic call in 10 minutes |

## 3. The answer: the ACK of a DM that came in

These rules are for a MeshTrax DM. A standard DM is answered by the radio itself.

| DM came | The ACK goes |
|---|---|
| Routed | At once, by the way the DM came, turned round. Heard straight from the sender before its repeater passed it on: after that pass-on is heard, 2 seconds at most, so the ACK does not land on the repeat |
| As a flood, first time | After 2 seconds, by the way of the copy heard best, turned round |
| As a flood again (the same message) | By flood: the routed ACK before it did not arrive |
| With a route the user pinned, or Pathfinder off | By the radio's stored route |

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
| Asking who hears this radio, while a message or a photo waits | once a minute | `MessageRetryService.askPace` |
| Wait limit | 1 hour (a setting) | `AppSettings.messageWaitLimitMinutes` |
| Automatic Discover calls | one in 10 minutes | `PathGraphService.autoDiscoverEvery` |

## What decides nothing

- **The radio's position.** The area table (which repeaters heard this radio in each area of about 500 m) is still recorded and shown on the Pathfinder screen. No route depends on it.
- **How loud a repeater is heard.** It rates a link; it does not make a repeater a start ahead of one that has proved itself.

## Tests

| Rule | Test file |
|---|---|
| Where a route starts, their own word | `packages/path_graph/test/start_tiers_test.dart` |
| Way back left behind | `packages/path_graph/test/way_back_left_behind_test.dart` |
| Where a route ends | `packages/path_graph/test/doorstep_ladder_test.dart`, `contact_gate_test.dart` |
| A silent try, waiting, the wait limit | `test/services/retry_pass_on_test.dart`, `retry_wait_limit_test.dart` |
| The ACK of a DM | `test/connector/meshtrax_dm_receive_test.dart` |
| Discover calls | `test/services/path_graph_service_discover_test.dart` |

A replay of a drive's recordings through the chooser is in `test/tools/pathfinder_replay_test.dart`. It compares two versions of the chooser on the same evidence and prints totals.
