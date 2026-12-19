# Pathfinder

Pathfinder helps your private messages (DMs) find their way across the mesh. It's on when you install MeshTrax fresh; if you installed before 1.8.8 it stays off until you turn it on. Words in **bold** are explained in the [glossary](glossary.md).

## The problem it solves

A LoRa radio can't reach far on its own. A message to someone across town has to pass through a chain of **repeaters**, like a bucket brigade.

To send a DM, your radio needs to know a **route**: which repeaters to use, in order. MeshCore radios remember only one route per contact, and when it stops working they keep trying it. MeshTrax then has to fall back to a **flood**: every repeater in range passes the message on. A flood usually gets there, but it's slow and keeps the whole area's repeaters busy.

## How it learns

Pathfinder listens. A flooded message collects the **repeater codes** of every repeater it passes through, and most of what the mesh carries is flooded: channel chatter, repeater **adverts**, delivery receipts, other people's messages. Each one shows which repeaters can hear each other.

From all of that, Pathfinder builds a map on your phone of:

- which repeaters hear each other, and how well;
- which repeaters can hear you;
- which repeaters can hear each of your contacts.

It's careful about what it believes. A repeater code it has never heard before only counts once it has been heard twice, at least 10 minutes apart. And a route only counts as proven when a message was delivered on it or a **trace** came back along it.

## What happens when you send

For every try, Pathfinder picks the way by a short list of rules. The first one that fits decides:

1. **Direct.** If you heard them with no repeater in between in the last 30 minutes (any message of theirs, or one of their adverts), the message goes straight to them. A direct try that gets no receipt ends this until you hear them directly again.
2. **Pathfinder's map.** Otherwise it takes its best route on the map: one that starts at a repeater that has proved it hears your radio, and ends at a repeater they hear.
3. **Flood**, only when the map gives no way.

One exception comes before rule 2, for a contact whose own radio answers (not MeshTrax, or a room): if the way back their radio has stored ends at a repeater you haven't heard for 10 minutes while others are heard, the message floods, so their radio learns the new way back.

**Where a route starts.** Only at a repeater that has proved it hears your radio: a message of yours was delivered through it, you heard it pass one on, it echoed your flood, or it answered your Discover call. A repeater your radio only hears never starts a route, however loud: hearing it says nothing about it hearing you. Each side keeps track of the repeaters that hear it; the way their message came never decides where yours starts. Of the repeaters that proved it, one heard in the last 2 minutes goes first, and one stays a good start for 10 minutes after it was last heard. One that isn't heard passing a message on keeps its place: on a busy mesh that happens a lot, even with a repeater that hears you well. Only two in a row, with no proof between, move it to the back. When none of them is heard right now, any that proved it and whose proof hasn't faded (about a day) may start. When none has proved it, Pathfinder sends a Discover call first; if nobody answers, the message floods, and the echo shows who hears you.

**Where a route ends.** At a repeater they hear: one their phone says it hears best, or one a message of yours was delivered through, first; then one that heard them carrying their messages, the newest first. A repeater that heard them reaches them too: their weaker signal got to it, so its stronger one gets back. A repeater seen only passing their latest message on from another repeater comes after those, and one that failed a send comes last. Each try ends at another of their repeaters, or goes another way to one already tried.

**How many tries.** The number of tries is the Max Message Retries setting. The best route goes first, then the best route again when Pathfinder rates it likely to work, then the next route, and the last tries are floods: two, or one when you have three tries or fewer.

**Listening for your own message.** Your radio hears the first repeater pass your DM on, and MeshTrax recognises the message as yours. If it doesn't hear that within a few seconds, your radio sends the very same packet once more; a repeater that did pass the first one on ignores the copy, so nothing travels twice. If the repeater stays silent the second time too and no receipt comes, nobody heard your message, so the try **doesn't count**: it's given back. One such silence moves nothing: it happens a lot on a busy mesh, so after the 5-second pause the message goes again from the repeater in use. A second silent try from the same repeater puts it in doubt: then a repeater that has proved it hears you since takes over, and the message goes again at once from it; with none, the next try asks a Discover call first, and with no answer the message waits, or floods at once when the repeater in use hasn't been heard for 10 minutes.

**Waiting.** A waiting message goes again as soon as a repeater is heard hearing you: one passing on something of yours, an echo of your own message, or an answer to a Discover call. While it waits, your radio asks who hears it, at most once a minute. A message that waits longer than the "Wait for a repeater" setting (1 hour unless you change it) shows Failed, so your later messages to the same person can go. A receipt that arrives up to 5 minutes after Failed still marks it delivered.

**When nobody echoes a flood.** If no repeater passes your flood on but one was heard in the last minute, it goes again at once as a new packet, once: two radios most likely sent at the same moment, and each flood costs the whole mesh. Otherwise it waits like a try nobody heard. With no repeater heard for 10 minutes it doesn't wait: it uses its tries.

**A Discover call before a try.** When your radio has no repeater in use, or the one in use is in doubt or hasn't been heard for 10 minutes and no other has proved it hears you since, a try that starts at a repeater sends one short **Discover** call first and waits five seconds for the answers; the best of them starts it. Every call a message or a photo needs goes at most once a minute, never two at once. Asked under a minute ago with nobody answering, a message floods at once, or waits when the repeater in use is only in doubt. Pathfinder calls on its own only after a message ended undelivered with no echo, at most once every 10 minutes.

**To a contact on MeshTrax.** Two phones that both run MeshTrax send each other MeshTrax's own DMs, which reach farther and carry more. If no try got a MeshTrax receipt, the last try goes as a standard DM, which their radio keeps.

## Delivery receipts

When your DM arrives, the other radio sends back a short receipt, the **ACK**, and MeshTrax marks your message delivered. The way home for that receipt is chosen by the *receiving* radio, not by you. If your message came in on a route, the radio answers along the route it has stored for you, or floods the receipt if it has none. It does this a fifth of a second after the message arrives, before any app on that side has seen it. A message that arrived by flood is answered by flood, whatever is stored.

**A MeshTrax DM is answered by the phone.** When a DM from another MeshTrax phone reaches you, MeshTrax itself sends the receipt, not your radio, on a route Pathfinder chooses as it does for a DM: it starts at a repeater that proved it hears your radio. The way their message came only tells Pathfinder which repeater heard them. When it came on a route, the receipt goes at once, or, when your radio heard it straight from them before their repeater passed it on, just after that repeat, so the two don't collide. When it came as a flood, the receipt floods after 2 seconds, as your radio answers a standard DM that came by flood. With a route you picked yourself, or Pathfinder off, the receipt goes on your radio's stored route.

The rest of this section is about standard DMs, which the radio answers itself.

So a stale stored route loses receipts: your message got there, but you never learn that, and you resend for nothing. Nothing you do on your side can steer the receipt. What Pathfinder can do is make sure *your* radio answers well, for the people who write to you.

**Keeping your radio's stored routes good.** For every contact you've chatted with in the last week, and every favourite, Pathfinder keeps the route stored on your radio set to its best proven route to that contact. It does this quietly in the background, so when their message reaches you, your receipt leaves on a route Pathfinder trusts. When Pathfinder knows no route to someone, it clears the stored one, so your receipt floods rather than follow a route nobody has proven. A route the mesh itself has just handed your radio, in a path reply after a flooded message, leads for 10 minutes before Pathfinder's own choice takes over.

**Stepping down.** If the same message reaches you a second time, the sender didn't get your receipt. Pathfinder takes the hint and moves your stored route one step down its list for that contact, and after a few repeats clears it, so the last receipts flood. A repeat is never held against the route, though: the sender's timer may simply have been short.

**Staying out of the way.** A contact's stored route is rewritten at most once every 10 minutes, except that a route Pathfinder has stopped listing is replaced at once. A contact is left alone while a message of yours to them is still being tried, and for 6 minutes after one of yours failed every attempt. A guessed route is stored only as the first choice, with one guessed hop at most. And if you picked a route for a contact yourself in the routing dialog, Pathfinder never touches it.

One thing this doesn't change: Pathfinder never uses the stored route for its own sends; those always go on its list and then flood.

**When a flood teaches the wrong way back.** A radio answers the first copy of a flooded message it hears, and that answer tells the sender which way to reach it. If your radio happens to hear a far repeater directly, that copy always arrives first, and the sender is taught a way back that ends at that repeater, heard well or not. MeshTrax does not correct this yet. Version 1.12.0 sent the sender the route of a later copy of the same message as a correction, but that route could be a long detour (up to 14 repeaters in the field), so the correction was taken out again until it can send the best way back Pathfinder knows.

**Two receipts for every message.** A direct message that reaches you on a route is always answered with two receipts (ACKs), so the sender has two chances to hear one. There is no setting for it. Your radio sends the first on its stored route. With Pathfinder on, MeshTrax sends the second on another route, and your radio is set to send only its one. With Pathfinder off, your radio sends both on the same route. If the Bluetooth link to your radio drops, the radio sends one receipt on its own until MeshTrax is connected again.

## What you see

- An **amber path icon** on a message means it went out on a Pathfinder route.
- Sometimes Pathfinder fills a gap with a guess: a link it has only heard used in the other direction. The message line then says how many hops were guessed. If the message is delivered, the guess is proven. If it fails, it costs one attempt and Pathfinder doesn't keep the guess.
- Pathfinder has its own screen. Pick a contact there to see how Pathfinder would reach them and how likely delivery is; send a Discover or a trace yourself; mark a repeater that moves (one in a car, say); and save what Pathfinder has learned to a file, restore it, or clear it. Once Pathfinder is on, the Chats screen menu opens it too.

## Give it time

A new map knows nothing, so at first your messages go direct to the people you hear directly and flood to the rest until Pathfinder learns a route. After some hours of listening in one place it starts to offer routes. Expect little on the first day, and again whenever you move somewhere new.

## More than one mesh

If you take your radio to another area, the repeaters there are different. Once your map is well established and most of the repeaters you hear after connecting are new to it, MeshTrax asks whether to start a new map (a **graph**) for this area and give it a name. Your old map stays, and you can switch back on the Pathfinder screen.

## Turning it on and off

**Settings → App Settings → Pathfinder** opens the Pathfinder screen; the switch is at the top. Turn it off and your radio routes exactly as it did before.

## Privacy

Pathfinder's map stays on your phone. With a radio that has GPS turned on, it also remembers which repeaters heard you in each area of about 500 m, never your exact spot. That information goes into a backup only when you choose to include it. See the [privacy policy](privacy.md).

## For developers

The design, the decisions behind it and the rules for what counts as proof are in [technical/path-graph-design.md](technical/path-graph-design.md). The receipt steering is [radio_route_keeper.dart](../lib/services/path_graph/radio_route_keeper.dart); its opening comment is the spec.
