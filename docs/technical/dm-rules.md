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

For each try the first rule that applies decides. A DM's tries and the ACK of a DM that came in ([section 3](#3-the-answer-the-ack-of-a-dm-that-came-in)) are chosen here alike.

| # | Rule | When | Then |
|---|---|---|---|
| 1 | Direct | The contact was heard with no repeater between us in the last 30 minutes (a zero-hop advert counts), and no direct send has failed since | No repeater |
| 2 | Way back left behind | The contact's own radio answers (standard firmware, or a room), and the repeater its way back ends at has not been heard for 10 minutes while other repeaters are heard (any repeater, proved or not: hearing one says where this radio is; final review, 2026-12-12) | Flood, so their radio learns the new way back. A room gets a flooded login first |
| 3 | Graph route | Otherwise, when Pathfinder knows repeaters on both sides | The best route from a repeater that may start it to a repeater of theirs, in the orders below |
| 4 | Flood | Nothing above gives a route | Flood |

Rule 2 never applies to a contact on MeshTrax: their phone picks the way back itself. It also does not apply while nothing is known of their way back. The app asks for no position; a move is read from the radio alone.

### Where a route may start

A route starts only at a repeater that has **proved it hears this radio**. Each side keeps track of the repeaters that hear it (owner, 2026-12-01: "We keep track of the repeaters that hear us, we don't want anyone telling us that"). A repeater this radio only hears never starts a route: hearing it says nothing of being heard by it (owner, 2026-12-12: "Why on earth would I try and send a message starting at a repeater I can hear but it can not hear me. That makes zero sense." Field, the same day: A277, which RedTail's radio hears at -6 dB and which never hears it, started DM after DM and passed none on, while AA77, heard at +12 dB, had proved itself many times). Their packets tell Pathfinder which repeater heard them and which links carry; they never say where my route starts.

- With no repeater proved, the DM asks first which repeaters hear this radio (a Discover before the first try, [section 2](#2-the-tries-how-many-and-when-one-is-over)) and starts at one that answers. With no answer it floods: any repeater that hears it passes it on, and the echo proves which.
- When the repeaters that proved it stay silent, the DM waits and asks who hears this radio, as [section 2](#2-the-tries-how-many-and-when-one-is-over) says.
- Of those that proved it, a repeater **heard from now** goes first: heard, or proving it hears this radio, in the last 2 minutes. One stays so for 10 minutes after it was last heard. While any that proved it is heard from now, one that is not starts nothing. A repeater that never proved it counts for nothing here (rule audit, 2026-12-12: A277, heard a moment before and never proved, held AA77 back, and the DM flooded).
- A proof never runs out for this: a repeater proved a day ago and heard now is one of the first group. How long ago it last proved itself ranks it, it does not drop it (field, 2026-12-12: AA77, heard at +12 dB 47 times an hour, last proved 26 hours before, had dropped out of the list).

"Proved" means a delivered send, a packet of mine heard being passed on (a DM, an ACK, a photo packet), an echo of a flood of mine, a path reply naming it, a trace, or an answer to a Discover call.

- A delivered send proves its route only when its first repeater was heard passing it on, or could not be listened for. Their phone opens a packet of mine from any hop it hears, this radio's own too: a send whose first repeater was listened for and passed neither copy on, then delivered, proves nothing of that repeater or the route, and when its ACK comes late, the repeater's silence is taken back. An ACK of mine their next DM says arrived is judged the same way (rule audit, 2026-12-12).
- An echo is this radio's only when it opens with this radio's key, where the radio can tell: two bytes alone match a stranger sharing its first key byte (rule audit, 2026-12-12).
- The route the radio stores for a contact, which its own ACKs ride, is Pathfinder's best for favourites and contacts chatted with in the last 7 days. Any other contact's is replaced too when it starts at a repeater that never proved it hears this radio: an older build wrote such routes (rule audit, 2026-12-12).

They are tried in this order, a later group only when the earlier ones give no route:

1. proved, and heard in the last 2 minutes;
2. proved, and heard in the last 10 minutes; while none that proved it is heard from now, any proved one whose proof has not faded (about a day after it last proved itself);
3. proved, and failed two sends of mine in a row since it last proved itself. One failure moves no start: on a busy mesh a repeater that hears this radio well often passes a send on unheard, or misses one (owner, 2026-12-12: "It happens a lot"; field, the same day: RedTail heard AA77, at +12 dB, pass on neither copy of two DMs, and both were delivered on that very try).

### Where a route may end

A repeater of theirs is one their phone said it hears best, one a send of mine was delivered through, or one heard carrying their packets. One heard carrying their packets may end a route though nothing says they hear it: their weak signal reached it, so its strong one reaches them (owner, 2026-12-12: "A repeater that can hear them has about a 99.9% chance of going the other way."). It does not hold the other way round: a repeater this radio hears may not hear this radio, so only one that proved it does starts a route. They are tried in this order:

1. the repeaters their phone said it hears best, on its latest MeshTrax DM or ACK in the last 30 minutes: the best first, one at a time;
2. delivered through, or named by their phone before;
3. only heard carrying their packets, the newest heard first, one at a time;
4. seen only passing their newest packet on (it did not hear them itself);
5. any that has failed a send since its last delivery.

Each try of a message ends at another repeater of theirs, or goes another way to one already tried.

**Two chances.** Among the routes to one end, one whose repeater before it is also on their list goes first, when it is rated at least 90% as likely to arrive as the best, both chances counted. Their phone opens a MeshTrax packet from any repeater on its route it hears, not only the last, so it may hear it at that repeater, or else at the end.


### The log line

Every choice writes one line, tag `PathGraph`:

```
way to NAME: choice[direct | graph | flood] the route: why; then the next routes
```

The same answer is written once, not on every ask.

## 2. The tries: how many, and when one is over

| Rule | What happens |
|---|---|
| The ladder | With Pathfinder: the best route, the best route again when it is rated likely to work, the next route, then floods. The number of tries is the Max Message Retries setting. The last two tries are floods (one, with three tries or fewer) |
| Planned when its turn comes | A message queued behind another is planned when its turn comes, not when it was typed: the messages ahead may have changed what Pathfinder knows (field, 2026-12-10 and 12: messages queued while a failed try had flipped the ranking went first on a route rated 24%, though the one at 94% had just delivered the message ahead) |
| One try, one packet | Every copy of a try is the same bytes, and only a new try is a new packet. The radio builds a standard DM's copies the same; the app keeps each MeshTrax DM try's packet and sends that again. A repeater that has passed a packet on drops the same packet unsent, so a copy costs the mesh nothing. A second copy on a route chosen again while it waited for quiet air goes another way under the same number: a pass-on that fits both ways proves neither first repeater (final review, 2026-12-12) |
| Listening for the pass-on | After a routed send the app listens for the first repeater passing the packet on, for as long as that packet takes (its own size, a MeshTrax DM's or a standard DM's). Not heard: the same packet goes out once more |
| Timers guess, what is heard decides | A watch that runs out only guesses. Whether a try was carried is settled when its ACK wait ends. A pass-on or echo heard later than its watch allowed counts in full, and the ACK wait starts again from it (field, 2026-12-01: a pass-on 0.23 s late cost a DM 36 s). A copy of a send whose try has gone again since, as a new packet, proves that send's own first repeater and leaves the new one alone |
| A silent try does not count | Not heard passing either copy on, and no ACK by the end of its ACK wait: the try is given back and the message waits. Only then is Pathfinder told that repeater did not hear this radio, and only then does the radio ask which repeaters hear it, never while an ACK could still be on its way back. One such silence does not move a repeater that proved it hears this radio back among the starts; a second in a row, with no proof between, does ([section 1](#where-a-route-may-start)). When its first repeater proved it hears this radio in the 2 minutes before, the message goes again once after the 5-second pause between tries, with no new proof: such a silence is far more often a send it missed, or a pass-on this radio missed, than a move (owner, 2026-12-12: "It happens a lot"; simulator, the same day: a DM whose repeater had passed this phone's ACKs on 15 s before waited 4 minutes for a Discover answer). A second silence waits for a proof, only for what is left of the first silence's pause: going again must not put the wait off (simulator, 2026-12-12) |
| Another repeater proved itself | When another repeater that may start a route proved it hears this radio in the last 2 minutes, a silent try's message does not wait: the silence is that repeater's, not the radio's. It goes again at once as a new packet on a route planned afresh, only when that route starts at none of the repeaters this message's tries found silent (final review, 2026-12-12: the second went straight back to the first silent one), and then asks no Discover: the other repeater's proof answers it. One that waits asks as usual. Twice at most, then it waits (field, 2026-12-12: three DMs waited 47 s to 4 minutes after A277 while AA77 had proved itself 10 to 22 s before) |
| A timed-out try is told at once | A try whose ACK wait ran out is told to Pathfinder as failed at once, once for each send, so a Discover the failure calls for can go out in the 5-second backoff (a silent first repeater's within a second) and its answers count when the next try is planned. Its ACK after that takes the failure back: it was late, not lost. A silent try's too: its silence is taken back, though it proves nothing of the route. Once the attempt has gone again as a new packet, which keeps the ACK code, an ACK is taken for the new packet unless it names the try, as a MeshTrax ACK does, or carries the first send's attempt byte, as a standard ACK heard on the air does. Pathfinder holds each failure by itself, so two tries on one route told failed are each taken back (review, 2026-12-12: ACKs 0.3 to 1 s late left a failure beside the delivery, which flipped the ranking, and a DM typed then went on the worse route) |
| Waiting | A waiting message goes again when a repeater is heard hearing this radio: an echo of my own packet, a pass-on of a DM or an ACK of mine, a path reply, a copy of a photo packet of mine, or an answer to a Discover call (field, 2026-12-12: a repeater answers at most 4 Discover calls in 2 minutes, from anyone, so on a busy mesh an answer can take minutes). It goes once Pathfinder has filed what was heard, so its route is planned from it. While it waits the radio asks who hears it, once a minute at most, on one clock with a photo waiting the same way ([photos](photos.md)) |
| The wait limit | A message that has waited this long fails, so later messages to the contact can go. A setting, "Wait for a repeater", 1 hour by default |
| A flood nobody echoed | Sent again at once as the same packet, up to twice (once, for a message that has waited for a repeater before), when a repeater was heard in the last minute. Otherwise, with no echo and no ACK by the end of its ACK wait, it waits like a silent try. With no repeater heard for 10 minutes it does not wait: it uses its tries |
| Three tries with no answer | After three routed tries in a row to one contact got no ACK, the next messages try only the best route before the flood, for an hour or until a routed try is answered |
| The last try | To a contact on MeshTrax, when no try got a MeshTrax ACK, the last try goes as a standard DM, which their radio keeps |
| Their MeshTrax not running | When their radio answers that standard DM and their phone answered none of the MeshTrax tries (version 0; after version-1 tries, version 0 gets its turn first, as a 1.12.1 app drops version 1 unread), their radio is on and their MeshTrax is not running. DMs to them then go as standard DMs from the first try, and the message box shows "Standard", until their phone sends a MeshTrax DM or ACK (1.12.2 sends one back for a standard DM of mine, once a minute at most), the user taps the button, or an hour has passed (field, 2026-12-02: three DMs took a minute each, the standard DM answered in under a second). A MeshTrax packet of theirs before their radio's ACK decides nothing |
| A late ACK | An ACK up to 5 minutes after "Failed" still marks the message delivered |
| A Discover before the first try | When no repeater that may start a route has proved it hears this radio and failed no send since, one Discover call goes out first and the try waits 5 seconds for the answers; one already waiting to go for another reason goes now as this one (rule audit, 2026-12-12: a silent repeater's doubt hid this check, and a DM went with no Discover). At most one automatic call in 10 minutes, and none within 2 minutes of another phone's call (a repeater answers 4 in 2 minutes, from anyone); a call held so is said in the log |

## 3. The answer: the ACK of a DM that came in

These rules are for a MeshTrax DM. A standard DM is answered by the radio itself, and by the phone as in [section 4](#4-who-runs-meshtrax).

| DM came | The ACK goes |
|---|---|
| Routed, version 0 | At once, by the chooser's way ([section 1](#1-the-chooser-which-way)), as a DM goes. The way this DM came tells Pathfinder who heard them and which links carry, with their list, before the route is chosen; it never says where the ACK's route starts. Heard straight from the sender before its repeater passed it on: after that pass-on is heard, 2 seconds at most, so the ACK does not land on the repeat |
| Routed, version 1 | The same; it carries no way |
| As a flood | By flood, after 2 seconds, so the DM's own copies have passed. It says the way of the copy heard best. A routed ACK back along the flood's way needs every link of it: 2 of 16 arrived in the field (2026-11-30), and in the route study (2026-12-04) a DM's first flood answered so delivered 3 times in 48, answered by flood 32 in 53. MeshCore answers its own flooded DMs by flood too |
| With a route the user pinned, or Pathfinder off | By the radio's stored route |
| They send it again | The ACK of the try before did not reach them: the next ACK takes the first way again, once, unless its first repeater, heard here lately, passed neither copy of that ACK on; then the chooser's next ways, as a DM's ladder repeats its best route (review, 2026-12-12: of one phone's ACKs, the best way's arrived 10 times in 15, the next ways' 1 time in 6). The lost ACK is held against its way until their next DM says which ACKs arrived; only that ACK's own arrival takes it back, not another's on the same way (review, 2026-12-12) |
| The second ACK of a standard DM that came by flood | Pathfinder is told of every copy of the flood that comes within 3 seconds of the first, and keeps the way of the one heard best; a copy later still came the long way round. The route is chosen after 2 seconds, once the other copies have come: Pathfinder's route that ends at the repeater that heard the sender on the copy heard best, not on the first, starting, as every route does, at a repeater that proved it hears this radio (field, 2026-12-12: it went on A277 alone, the way of a copy heard at -4 dB, 75 ms before the copy through AA77 came in at +12 dB) |
| Not heard passed on | An ACK is listened for, as a DM is: a routed one for its first repeater's copy, when this phone has heard that repeater lately; a flooded one for any repeater's copy, while this phone has heard a repeater lately (about 10 seconds). Not heard: the same packet goes once more, and no more. A copy heard passed on after its watch ended still counts, for 30 seconds (final review, 2026-12-12: a copy held for quiet air was passed on after the watch). A routed ACK's first repeater this phone has not heard lately is listened for too, only to learn from: its silence says nothing. One lost ACK costs the sender a whole try, and for a flooded DM another flood of it. The MeshTrax ACK for a standard DM ([section 4](#4-who-runs-meshtrax)) is listened for the same way. Heard passed on, an ACK proves its first repeater hears this radio, as a DM's pass-on does, routed or flooded, whatever DM it answered: a waiting DM goes again, and Pathfinder is told (field, 2026-12-12: a DM waited 4 minutes while its first repeater passed on five of this phone's ACKs) |
| No ACK reached them, and this phone sends them a DM | The DM says it: every version-1 MeshTrax DM names the last DM of theirs this phone got, and the tries of it that arrived, for 15 minutes after it arrived. Their phone takes that DM as delivered, as a late ACK would say, a DM it had given up as failed included. The newest try named stands for the delivery; Pathfinder is told each earlier one arrived, as an ACK's list of tries tells it. A DM already answered, or one sent before their app started, is left as it is (owner, 2026-12-06: "a free way to get an extra ACK out") |

The DM's way and list reach Pathfinder before its ACK's route is chosen.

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
| Failed sends in a row that move a proved repeater last among the starts | 2, with no proof between | `PathGraphConfig.silencesToMoveBack` |
| Copies of one packet come within | 3 seconds | `PathGraph._copiesWithinMs` |
| Wait before the ACK of a flooded DM | 2 seconds | `TimeoutHelper.floodAnswerWaitMs` |
| A late ACK still counts, and a DM names the DM of theirs that arrived, for | 15 minutes | `TimeoutHelper.lateAckWindow` |
| Wait for the pass-on before the ACK of a routed DM heard before it | 2 seconds at most | `TimeoutHelper.passOnAnswerWaitMs` |
| An ACK's copy heard passed on after its watch still counts for | 30 seconds | `MeshCoreConnector.meshTraxAckLateGrace` |
| Listening for the first repeater's pass-on, of a DM or an ACK | the packet's airtime x 3.5, and 1 second | `TimeoutHelper.passOnWaitMs` |
| Between a silent try and its next send | 30 seconds, from the end of its ACK wait; 5 seconds, once, when its first repeater proved it hears this radio in the 2 minutes before | `MessageRetryService.repeaterCooldownMs`, `retryBackoffMs` |
| Another repeater's proof that sends a silent try's message again at once | in the last 2 minutes, twice a message at most | `MessageRetryService.rerouteProofWindow`, `maxQuickReroutes` |
| The radio's area keeps a reading past its edge by | about 150 m (0.3 of an area) | `PlaceCell.covers` |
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

- **The radio's position.** The area table (which repeaters heard this radio in each area of about 500 m) is still recorded and shown on the Pathfinder screen. No route depends on it. Every move needs the next reading to agree, the move after a move too, and a reading less than about 150 m past the area's edge is still in it, so a radio standing near the line between two areas stays put (field, 2026-12-12: 55 false moves in a morning, always between the same two areas).
- **How loud a repeater is heard.** It rates a link; it does not make a repeater a start ahead of one that has proved itself.

## Tests

| Rule | Test file |
|---|---|
| Where a route starts: only where a repeater proved it hears this radio, never set by their packet | `packages/path_graph/test/start_tiers_test.dart`, `doorstep_gate_test.dart`, `test/services/path_graph_service_their_packet_test.dart` |
| Way back left behind | `packages/path_graph/test/way_back_left_behind_test.dart` |
| Where a route ends | `packages/path_graph/test/doorstep_ladder_test.dart`, `contact_gate_test.dart` |
| Their best repeaters first, two chances | `packages/path_graph/test/their_best_test.dart` |
| Who runs MeshTrax, the two versions, the MeshTrax ACK for a standard DM, standard while their MeshTrax is not running, what each packet carries | `test/connector/meshtrax_dm_send_test.dart`, `meshtrax_dm_receive_test.dart`, `packages/traxproto/test/direct_message_test.dart` |
| The list each phone sends | `test/services/path_graph_service_place_test.dart` |
| One try, one packet; a silent try, heard late, waiting, the wait limit | `test/services/retry_pass_on_test.dart`, `retry_liveness_test.dart`, `retry_wait_limit_test.dart`, `test/connector/meshtrax_dm_send_test.dart` |
| The ACK of a DM, its second copy, and its pass-on as proof | `test/connector/meshtrax_dm_receive_test.dart`, `test/path_lab/adapter/frame_adapter_test.dart` |
| A queued message planned when its turn comes | `test/services/retry_queued_plan_test.dart` |
| A proof never runs out for a start, another start proved lately | `packages/path_graph/test/start_tiers_test.dart`, `test/services/retry_pass_on_test.dart` |
| A timed-out try told at once, and taken back by its late ACK | `test/services/retry_per_attempt_report_test.dart`, `retry_pass_on_test.dart`, `shared_ack_code_test.dart`, `retry_and_protocol_test.dart`, `path_graph_service_take_back_test.dart` |
| The next ACK's way, the second ACK of a flooded DM | `test/connector/meshtrax_dm_receive_test.dart`, `second_ack_test.dart` |
| One route write at a time, a timer's too | `test/connector/path_lock_test.dart` |
| A waiting message woken once Pathfinder has filed what woke it | `test/connector/parked_wake_test.dart` |
| The radio's area, and no move at a line between two | `test/services/path_graph_service_place_test.dart`, `place_cell_test.dart` |
| The MeshTrax ACK for a standard DM, and its second copy | `test/connector/meshtrax_dm_send_test.dart` |
| A DM says which DM of theirs arrived | `test/connector/meshtrax_dm_send_test.dart`, `packages/traxproto/test/direct_message_test.dart` |
| Discover calls, none when a silent try goes again at once from another start | `test/services/path_graph_service_discover_test.dart` |

A replay of a drive's recordings through the chooser is in `test/tools/pathfinder_replay_test.dart`. It compares two versions of the chooser on the same evidence and prints totals.
