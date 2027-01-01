# MeshTrax message format

> **What this is:** how MeshTrax writes replies, reactions, GIFs, cards and
> other extras into a message, so other apps can read them. You don't need
> this to use MeshTrax. It's for people building or testing apps that talk to
> MeshTrax users. Terms are explained in the [glossary](glossary.md); the
> exact text that travels over the radio is called the "wire text".

MeshCore chat carries plain text. Everything MeshTrax adds on top of it,
replies, reactions, GIFs, markdown, cards and drawings, is plain text too,
so a message is still readable on an app that understands none of it. This
page lists everything MeshTrax sends and everything it reads, including
formats from other apps that it reads but never sends.

| Feature | MeshTrax sends | MeshTrax also reads |
|---|---|---|
| Mention | `@[Name]` | |
| Reply | MeshCore One reply | older MeshTrax `@[Name] re:…` |
| Reaction | MeshCore One reaction | meshcore-open `r:HASH:INDEX`, older MeshCore One emoji-first order |
| GIF | Giphy link (default) or `g:ID` | `media.giphy.com` links |
| YouTube | the link as typed | the link, shown with its picture |
| Markdown | whatever the user types | |
| Cards | `Location:`, `SOS:` and its repeats, Got it and `SOS cancelled`, `Event:`, `Notice:` | `Alert:`, `Weather:` and `Wx:` from weather bots, `m:` marker, `loc:`, `[LOC]` and `[WAY]` lines, bare coordinates and maps links, Google Calendar shares, `meshcore://` links |
| Drawings | `SVG:` and path data | |
| Compression | `s:` SMAZ, only when switched on | `s:` SMAZ, always |

A channel message arrives from the radio as `Name: body`; the firmware adds
the sender's name. Everything below is about the body. Direct messages and
room posts carry the body alone.

## Mentions

`@[Name]` names a contact or channel member. MeshTrax inserts it with a
trailing space when you tap a name or pick one from the `@` list.

- A mention is drawn as a highlighted, tappable name.
- Any `@[Your name]` in a message (case-insensitive) counts as a mention of
  you: it notifies even in a muted channel when **Mention notifications** is
  on. A reply to you always carries your mention, so replies notify too.
- Leading mentions are addressing, not content. When MeshTrax matches a
  reply quote or a reaction hash against a stored message, it also tries the
  text with leading `@[Name]` mentions removed, because other apps quote and
  hash the message as they display it.

## Replies

### What MeshTrax sends

MeshCore One's reply format, in channels and rooms (MeshTrax has no replies
in direct messages):

```
@[{name of the person replied to}]
>{first 10 characters of their message}..
{reply}
```

For example:

```
@[Ann🌲]
>Heading to..
Nice!
```

- The quote is the first 10 characters of the original, whitespace
  collapsed to single spaces and trimmed. `..` follows only when the
  original was longer. Characters are counted as code points, so the cut
  never sends half of an emoji as a broken character; a combined emoji,
  such as a flag, can be cut between its parts.
- Mentions at the start of the original are left out, so the quote starts
  at its words, as MeshCore One's does. Ten characters of
  `@[Long name] see you` would otherwise be part of the mention, and fit
  every message to that person. An original that is only a mention is
  quoted as it is.
- When the reply is too long to fit, the quote shrinks to 6 characters, and
  if that still doesn't fit the quote line is dropped, leaving
  `@[Name]` + newline + reply.
- MeshTrax stores only the reply text with a link to the original, and
  rebuilds the wire text from that on every retry or resend.

### What MeshTrax reads

- **MeshCore One**: the format above. A `..` at the end of the quote is
  dropped before matching.
- **A reply to a reply**: an app that doesn't read replies shows the reply
  above as it went out, so its quote starts with that reply's quote line:
  `>>Heading t..`. MeshTrax compares a quote with the text each message went
  out as, not only with the reply text it shows, so the quote still finds
  the reply it came from.
- **MeshTrax before it switched to that format**:
  `@[Name] re:{quote}…{reply}` on one line. The marker may be `…` or `...`,
  `re:` is case-insensitive, and the reply may start on a new line.

A plain mention, `@[Name] hello`, is not a reply. That is also what a reply
from meshcore-open looks like: it sends `@[Name] {reply}` with no quote.

### Finding the original

For an incoming reply MeshTrax looks for a message from the named sender
whose text starts with the quote. The comparison ignores case, collapses
whitespace and strips leading mentions on both sides.

- **Channel**: first among the messages that arrived in the last 48 hours,
  then in the whole channel. The most recent match wins. Tapping a quote
  that didn't link searches the whole channel again, taking the nearest
  match before the reply, else the nearest after it, so an original that
  arrived after the reply is found too.
- **Room**: among the posts loaded on screen, the nearest one before the
  reply. Tapping a quote whose original isn't loaded pages back through
  older posts until it is found.
- **Direct message**: a reply isn't linked to its original. It shows as it
  was sent, quote line included.

When found, the quote bubble shows the full original and tapping it jumps
there. When not found, the quote bubble shows the quoted characters and the
name.

A quote that ends inside a mention is never found. MeshTrax before 1.10.3
sent those for an original that starts with a long mention.

## Reactions

### What MeshTrax sends

MeshCore One's reaction format:

| Where | Wire text |
|---|---|
| Channel | `@[{author of the message}]{emoji}` + newline + `{hash}` |
| Room | `@[{author of the post}]{emoji}` + newline + `{hash}` |
| Direct message | `{emoji}` + newline + `{hash}` |

For example `@[Ann🌲]👍` + newline + `kryv4zmp`. An app that does not know
the format still shows a readable `@[Ann🌲]👍`.

**Hash**: the first 5 bytes of `SHA-256(UTF-8 text + sender timestamp as a
4-byte little-endian unsigned integer)`, written as 8 characters of
lowercase Crockford Base32 (`0123456789abcdefghjkmnpqrstvwxyz`, no i, l, o
or u).

_In plain words: the hash is a short fingerprint of the original message,
so the reaction can say which message it belongs to without repeating it.
SHA-256 is a standard way to compute such a fingerprint; Crockford Base32
writes it with letters and digits that are hard to confuse._

- **Text**: in a channel, the body after `Name: ` with spaces and tabs
  trimmed from both ends (never newlines). Mentions and reply markup are
  kept: a reaction to a reply hashes the full reply as sent, `@[Name]` line
  and quote line included. In a direct message or room, the text exactly as
  received.
- **Timestamp**: the sender's timestamp in seconds as it was on the air. For
  your own message that is the timestamp of the last attempt sent, since a
  retry is stamped again and the copy that got through is the one others
  hold.

The quick-reaction row offers the twelve emoji you used last, topped up from
👍 ❤️ 😂 🎉 👏 🔥 😮 😢 🙏 👀 ✅ 💯. Any emoji can be sent from the full picker.

### What MeshTrax reads

- **MeshCore One**, the format above, in either order: mention first
  (current) or emoji first, `{emoji}@[{name}]` (older MeshCore One builds).
  The message must be exactly two lines; the first line holds at most 8
  characters of emoji after the mention, and the second exactly 8 Crockford
  characters (upper or lower case; `O` is read as `0`, `I` and `L` as `1`).
- **meshcore-open** (and MeshTrax before it switched): `r:{hash}:{index}`,
  where the hash is 4 lowercase hex characters and the index is 2 lowercase
  hex characters pointing into a fixed table of emoji. The table is frozen
  in `ReactionHelper.reactionEmojis` and must never change, or old reactions
  would decode as the wrong emoji.

### Matching

- Where MeshTrax looks for the message a reaction belongs to:
  - **Channel**: the messages that arrived in the last 48 hours. A MeshCore
    One reaction that matches none of them is then tried against every
    message in the channel from the person named in its mention. A
    meshcore-open reaction names no one, so it is only matched within the
    48 hours.
  - **Direct message**: the whole chat.
  - **Room**: the posts that arrived in the last 48 hours.
- For a MeshCore One reaction, MeshTrax tries every stored form of each
  message's text (as received, trimmed, with leading mentions removed) with
  every timestamp the message was seen with, and prefers messages from the
  sender named in the mention.
- The same person reacting with the same emoji twice counts once.
- Two lines that merely look like a reaction are only treated as one when
  the hash matches. Until then the message is kept and shown as
  `{emoji}@[{name}]` with a reaction icon. If the original arrives later the
  reaction moves onto it and the placeholder disappears.

## GIFs

### What MeshTrax sends

Picking a GIF puts one of these in the message box:

- `https://giphy.com/gifs/{id}` when **Send GIFs as links** is on (the
  default). Other apps show a tappable link.
- `g:{id}` when it is off. This is the meshcore-open format: shorter, but
  other apps show it as raw text.

### What MeshTrax reads

The first of these found anywhere in a message, shown as the GIF:

- `g:{id}` (meshcore-open), with an id of at least 12 characters of
  `A-Z a-z 0-9 _ -`.
- `https://media.giphy.com/media/{id}/giphy.gif`
- `https://giphy.com/gifs/{id}` or `https://giphy.com/gifs/{title-words}-{id}`,
  with or without `www.` and a trailing `/`.

The scheme is optional on both links (`http://`, `https://` or none). A link
must stand alone, separated from other text by spaces or line breaks, so a
GIF still shows after a leading `@[Name]` or inside a reply. Any other text
in the message is shown under the GIF.

## YouTube links

A YouTube link is sent as typed: plain text, so every app shows the link.
MeshTrax also shows the video's thumbnail, the one its maker chose (or
YouTube's, where they chose none), fetched from YouTube by the video's ID:
`https://i.ytimg.com/vi/{id}/maxresdefault.jpg` (1280x720), or
`hqdefault.jpg` (480x360) for a video uploaded below HD. The rest of the
message is above it, and the video's short link below it in smaller type. A
tap on the picture or the link opens the link as written, after the same
question as any link. Until the picture arrives, or with no internet, the
short link shows at full size.

- **The short link** shows the video alone, however it was shared:
  `youtu.be/{id}`, or `youtube.com/shorts/{id}` for a Short. `https://`,
  `www.`, `m.`, a playlist and a share tag (`si=`, `is=`) are left out of
  what shows, not out of what opens. A start time (`t=42`, `t=1m30s` or
  `start=90`) shows after it: `youtu.be/{id} · 1:30`.
- **A Short** (`/shorts/`) is tall. A cover its maker uploaded is
  `sardefault.jpg`, which only Shorts with one have: MeshTrax asks for it
  first and shows it whole, in its own shape (often 9:16, though the video
  may be narrower). Otherwise YouTube keeps the Short's thumbnail in the
  middle of the wide one, on a blurred copy of itself; MeshTrax shows that
  middle, cut to the Short's own shape with 1% more off each edge so no
  blur shows at the sides. The shape comes from `frame0.jpg`,
  the Short's first frame, small (about 10 KB) and in the video's shape:
  a screen recording is narrower than 9:16, some Shorts are square. Where
  YouTube has no `frame0.jpg` the cut is 9:16. The box takes the same
  shape, 192 points wide or a little wider than its short link, never
  narrower than 9:21 nor taller than 448 points, with a smaller play mark
  low down, clear of the title most Shorts have in their middle. A
  `/shorts/` link to an ordinary video, whose first frame is wide, shows
  in the wide box. Measured on 711 Shorts from 695 channels against the
  picture YouTube's own page uses: the same picture for 659 (93%); most
  others show the thumbnail their maker chose where YouTube's page shows a
  frame. YouTube's other stills (`oardefault.jpg`, `oar2.jpg`) are often
  a frame YouTube took, not the maker's cover.
- **What YouTube says it hasn't** (404) isn't asked for again while the
  app runs, unless it had neither (a video just uploaded may have none
  yet). Other answers (a rate limit, a server error) move on to the
  next picture and are asked again next time. With no internet the short
  link shows alone, and the picture is asked for again when the message
  next comes into view.
- **A start time that can't be read** (a link cut mid-letter, so its `%`
  codes aren't UTF-8, or a time of a day or more) is left out; the
  picture and link show as usual.
**YouTube thumbnails** in App settings turns the pictures off.

The first of these found anywhere in a message, with `http://` or
`https://`, or starting with `www.`:

- `youtube.com/watch?v={id}`, the `v=` anywhere among the link's options
- `youtu.be/{id}`
- `youtube.com/shorts/{id}`, `youtube.com/live/{id}`, `youtube.com/embed/{id}`

on `www.`, `m.` or `music.` too. The id is 11 characters of
`A-Z a-z 0-9 _ -`. A message with a GIF shows the GIF only. With no
internet, no picture shows and the link stays as text.

## Markdown

MeshTrax draws markdown when **Show text formatting** is on. It is display
only: the text sent and stored is never changed, so reply quotes and
reaction hashes always work on what was typed. Other apps show the raw
characters. With formatting off, links, mentions and the other tappable
pieces still work and every markdown character is shown as typed.

| Type | Shows |
|---|---|
| `**bold**` | bold |
| `*italic*` or `_italic_` | italic |
| `***bold italic***` | bold italic |
| `__underline__` | underline |
| `~~strike~~` | strikethrough |
| `\|\|spoiler\|\|` | hidden until tapped |
| `` `code` `` | inline code (one line) |
| ```` ```code block``` ```` | code block |
| `# `, `## `, `### ` at the start of a line | large, medium, small header |
| `-# ` at the start of a line | small subtext |
| `- ` or `* ` at the start of a line | a bullet (•), with the text wrapping beside it |
| Two or more lines starting with `\|`, as `\|Day\|Hi\|Lo` | a table; the first line is its header |
| `[text](https://…)` | `text` as a link |
| `\*` | a literal `*` |

- Emphasis works within one line. An opening marker must be followed by a
  non-space, and a closing marker preceded by one. `_` and `__` do not open
  or close inside a word, so `snake_case_name` stays as typed.
- A code block may start with a language name on its own line (`dart`,
  `python`, `json` and other common ones); it is left out of what is shown.
  Nothing inside code is formatted.
- `[text](url)` only accepts `http` and `https` links, and only when the
  text does not itself look like an address, so a link can't pretend to go
  somewhere it doesn't.
- `\` escapes any of `` \ ` * _ ~ | [ ] ( ) # - @ ``.
- A list has one level: a bullet indented with spaces is a plain bullet.
  The marker needs a space and text after it, so `-5` and `*italic*` stay
  as they are, and `\-` at the start keeps a dash as typed.
- A mention is kept whole even when the name holds markdown characters.
- A table needs two or more lines in a row that start with one `|` (`||`
  starts a spoiler). The closing `|` and spaces around cells are optional,
  and a `|---|` line is allowed and left out, so a table copied from
  elsewhere still works; the shortest form saves bytes on the air. Cells
  are formatted inside; a `||spoiler||` in a cell works, and `\|` keeps a
  `|` in a cell. It is drawn on a soft rounded panel: the header small,
  grey and semi-bold with its capitals as typed, a line under it and
  hairlines between rows. Each column is as wide as its widest cell; a
  column whose cells are all numbers (`72`, `-4.5`, `910.525`, `12:30`,
  `40%`) lines up on the right with even-width digits. A message with a
  table may be as wide as a card (85% of the screen, at most 420 points),
  and a table wider than that is drawn smaller to fit.
- Previews, quotes and notifications show the text without markers, with a
  spoiler as `▮▮▮`, a bullet as `•` and a table's cells split by ` | `.

## Tappable pieces

Found in every message, formatting on or off, and never formatted inside:

- Web addresses and email addresses.
- `meshcore://channel/add?…` and `meshcore://contact/add?…` links: join the
  channel or add the contact.
- Coordinates (`lat, lon` with at least three decimals) and `geo:` URIs:
  open the map.
- `@[Name]` mentions.
- Hashtags (`#` followed by letters, digits, `_` or `-`): open the channel
  of that name, else the lowercase one, or offer to join it in lowercase.
  A hashtag channel's key comes from its name exactly as written, so `#Test`
  and `#test` are two channels. **Keep capitals** joins it as written; the
  Create a Hashtag Channel box works the same way.

## Emoji-only messages

A message of nothing but emoji, at most 5, is drawn large without a bubble
colour.

## SMAZ compression (`s:`)

SMAZ is a simple way to squeeze short English text into fewer bytes, so a
longer message fits. Base64 writes the squeezed bytes as plain characters.

MeshTrax decodes any message that starts with `s:` followed by Base64 SMAZ
data (the meshcore-open format). It sends one only when **SMAZ compression**
is switched on for that channel or contact, and only when the result is
shorter than the plain text. GIFs, cards and drawings are never
compressed. Apps that don't know the format show the raw `s:` text, so
only switch it on when everyone in the conversation uses an app that
reads it.

---

# Structured messages (cards)

MeshTrax uses one small, human-readable convention so a message can carry a
location, an SOS, an event or a notice that MeshTrax renders as a card while
every other app, and every person, still reads it as ordinary text. Anyone
can type one by hand from any app. Other MeshCore apps are welcome to adopt
it.

```
TYPE: field
field
field
```

## Rules

1. **Type.** The body starts with one of `Location`, `SOS`, `Event`,
   `Notice`, `Alert` or `Weather`, then a colon. `POI` is accepted as an
   alias for `Location`, and `Wx` for `Weather`; MeshTrax reads alerts and
   weather and sends neither (see
   [Weather alerts and reports](#weather-alerts-and-reports)).
   Case does not matter on receive; MeshTrax sends it capitalised. Reply and
   mention markup (`@[Name]`, a quoted `>` line) may come before it. An
   unknown type word is ordinary text. `SVG:` is a keyword too, but what
   follows it is path data rather than fields; see [Drawings](#drawings).
   `Repeater:` starts a [repeater status](#repeater-status), whose fields
   have a shape of their own.
2. **Separator.** Fields are separated by line breaks or by `|`; both are
   accepted. MeshTrax sends one field per line. Free text never contains
   `|` (it becomes `/`) or a line break (it becomes a space).
3. **Field shapes.** Every field is recognised by its shape, in any order:
   - **Position**: `lat, lon` in decimal degrees with at least three
     decimals, e.g. `47.070123, 15.440123`. A maps link that carries
     coordinates (Google Maps, Apple Maps, `geo:`) counts too.
   - **Link**: any `http(s)://` URL that is not a maps link.
   - **When**: `YYYY-MM-DD`, optionally ` HH:MM`, optionally an end as
     `-HH:MM` (same day) or ` - YYYY-MM-DD HH:MM` (another day). A date
     alone means all day. Local time, no timezone.
   - **Extension**: `key=value` with a lowercase key. Readers keep and show
     unknown keys. Defined keys:
     - `expires=` on a `Notice`: when it stops applying, in the when shape
       without an end (`YYYY-MM-DD` means the end of that day). MeshTrax
       pins a room's notice until then and greys it out afterwards. A time
       may carry its offset from UTC, as `at=` does
       (`expires=2026-11-18 16:45-06:00`); MeshTrax shows it in the
       reader's own time and sends it back in the phone's own offset. A
       time alone (`expires=18:30`, `6:30pm`, `6pm`) is the first such
       time after the notice was sent, in the reader's own time unless it
       carries an offset (`18:30-07:00`).
     - `wx=`, `id=`, `act=` and `src=` on a `Notice` or `Alert`: see
       [Weather alerts and reports](#weather-alerts-and-reports).
     - `alt=`, `hdg=` and `spd=` on a `Location`: the sender's altitude,
       heading and speed. MeshTrax sends them with My location when the
       sender picks "Position, heading, speed and altitude". `alt=35m` is
       metres above sea level. `hdg=270` is degrees clockwise from north,
       0 to 359, sent only while moving. `spd=15km/h` is the speed, and
       standing still is `spd=0km/h` with no `hdg=`. Each one is sent only
       when the sender's radio knows it. MeshTrax writes metric and shows
       each reader's own units. It also reads `ft` for altitude, and
       `mph`, `kn` or `m/s` for speed; a number with no unit is metres or
       km/h. A value it can't read is shown as sent.
     - `at=` on a `Location`: when the sender was there, or will be, as
       `YYYY-MM-DD HH:MM` in the sender's own time followed by its offset
       from UTC: `at=2026-12-08 14:30-08:00` (`Z` for UTC; a `T` in place
       of the space is read too). Readers show it in their own time zone.
       MeshTrax sends it from the Time row of My location and Point on
       map, anything from a year back to a year ahead; Now, the default,
       sends no `at=`, as every message carries the time it was sent. A
       value it can't read is shown as sent. This is the zone-in-the-time
       shape the weather proposal uses for `expires=`.
     - `expires=` on a `Location`: when the place stops applying, in the
       shapes it takes on a `Notice`; a time alone is the first such time
       after the place's `at=`, or after the message was sent when it has
       none. The pin leaves MeshTrax's map then, whatever the map's Last
       Seen filter says, and one already past when the message arrives
       puts no pin there. A place without one follows that filter when
       "Hide pins older than Last Seen Time" is ticked under it: its pin
       is hidden when its `at=`, or else the time it was sent, is before
       the window. An SOS pin never leaves by time. MeshTrax reads
       `expires=` on a `Location` and shows it as sent, but sends none; a
       value it can't read is no expiry.
   - **Free text**: anything else. The first free-text field is the title or
     label, the second the detail (the place of an event, a note on a
     location), the rest are extra lines.
4. **Required shapes.** `Location` and `SOS` need a position, `Event` needs a
   when, `Notice`, `Alert` and `Weather` need a line of text. Without them
   the line is ordinary text, so "Event: see you at 5" stays a sentence. In
   a `Notice` or `Alert` a when-shaped line is text; its date goes in
   `expires=`. In a `Weather` the first when-shaped line is a forecast's
   period.
   **The sender's own position.** A `Location` titled `My location` (any
   case, always English on the air) is where the sender is. Readers may
   show it as the sender's location, e.g. "Ann's location". A `Location`
   with any other title, or none, is just a place.
5. **Compatibility.** Readers show every field they do not understand, so a
   newer sender never hides information from an older reader. Writers may
   add shapes and keys and may reorder fields. New types are added by
   registering a keyword.

## Examples

```
Location: 47.070123, 15.440123

Location: My location
47.070123, 15.440123
at the trailhead

Location: My location
47.070123, 15.440123
alt=35m
hdg=270
spd=15km/h

Location: SCCARC Picnic
47.070123, 15.440123

Location: Meet here
47.070123, 15.440123
at=2026-12-08 15:00+01:00

Location: Water tap
47.070123, 15.440123
behind the hut

SOS: Broken leg, need help
47.070123, 15.440123

Event: Mesh meetup
2026-10-18 14:00-16:00
Hauptplatz
47.070123, 15.440123

Event: Fieldday
2026-10-18 - 2026-10-19
Schöckl

Notice: Repeater F857 down for maintenance on Saturday

Notice: Road to the summit closed
expires=2026-10-19 18:00
```

The same event typed by hand on one line:

```
Event: Mesh meetup | 2026-10-18 14:00-16:00 | Hauptplatz
```

## SOS

An SOS is the one card that keeps going until its sender stops it. It
needs nothing beyond the `SOS:` text above: the repeats, the answers and
the cancel are ordinary messages, so every other app shows them as text.

### What MeshTrax sends

In a channel other than Public, the SOS dialog sends the SOS itself and
keeps sending it:

| Message | Wire text | When |
|---|---|---|
| SOS | `SOS: {what happened}` + newline + `{lat, lon}` | When you tap Send SOS |
| Copy to Public | The same text | With the first message only, when **Also send to Public** is ticked (the default) and the SOS is in another channel |
| Repeat | The same text with the radio's latest position | Every 2 minutes in the same channel, every 5 minutes once anyone has replied, until you cancel. Never to Public |
| Got it | A reply to the SOS (see [Replies](#replies)) whose text is `Got it` | When a reader taps **Got it** on the card |
| Cancel | `SOS cancelled` | When you cancel: in the channel, and in Public too if the copy went there |

For example, an SOS, a repeat two minutes later, a reader's Got it and the
cancel:

```
SOS: Broken leg
36.460000, -116.870000

SOS: Broken leg
36.461234, -116.870000

@[Ann]
>SOS: Broke..
Got it

SOS cancelled
```

- The dialog asks the radio for its position as it opens and waits up to
  5 seconds for the answer, showing when the radio gave it ("Radio position
  from 2:02 PM (Just now)"). When the radio gives nothing new, the dialog
  says the position is the last one known, and how old it is if the radio
  said. Sending never waits for the answer.
- A repeat carries the radio's newest position, which MeshTrax asks for
  every 10 seconds while the SOS lasts. A position you typed or picked
  over the radio's goes out with every repeat instead. When the radio had
  none, the repeats switch to the radio's position once it has one.
- The repeats run in MeshTrax, not on the radio, so they stop if the app
  stops. MeshTrax keeps the SOS on the phone: when the app starts again
  within 30 minutes of the last repeat, the repeats carry on by themselves.
  After a longer break the SOS waits for you to tap **Send again** or
  **Cancel SOS**, because it may be a test left on or long over. A cancel
  that could not go out waits for the radio, even across a restart.
- While the radio is not connected nothing goes out; the first message,
  a repeat that is due or a cancel goes as soon as it is back.
- In Public itself an SOS goes once, with no repeats, no Cancel and
  nothing kept for a restart: the whole regional mesh can hear Public.
  The dialog says so, and still shows how old the position is. With the
  radio away it waits in the message box, as typed text does.
- One SOS at a time, Public aside. An SOS sent again in the same channel
  takes the new words and goes out at once as a repeat; one in another
  channel cancels the one before. One sent in Public is a message of its
  own: an SOS active in another channel goes on repeating there.
- In a direct message or a room, the SOS goes once, like any message
  there, with that chat's own delivery receipt.

### What MeshTrax reads

- **Repeats.** An `SOS:` from the same sender in the same channel, sent no
  more than 30 minutes after that sender's last one (by the sender's
  clock), with no cancel in between, is a repeat. MeshTrax shows one card:
  it takes the newest position and time ("Updated 2:06 PM") and stays where
  the first one stood in the chat. A copy with a time already seen is a
  relayed copy and only counts as heard. A repeat older than the one shown
  changes nothing. After 30 minutes of silence, or sent after a cancel,
  an `SOS:` is a new SOS with a card of its own. Repeats and cancels are
  put in order by the sender's clock, the one clock all of them carry,
  never by the times the chat shows, which MeshTrax corrects where a
  clock looks wrong.
- **Answers.** Any reply to an SOS, `Got it` or anything else, tells its
  sender that one more person got it. The sender's chat shows who.
- **Cancel.** A message whose first line is `SOS cancelled` (any case,
  `canceled` too, a full stop or `!` after it allowed) closes every open
  SOS card of its sender in that channel sent before it. The message
  itself shows as it is. A closed card is greyed out, says when it was
  cancelled, and leaves the pinned bar.
- **Alerts.** A received SOS always alerts: in a muted channel, and with
  channel or direct message notifications switched off. It comes on a
  notification category of its own, **SOS alerts**, with the alarm sound.
  A repeat alerts again, unless the chat is open in front of you, you
  dismissed its pin, or you replied to it. A cancel replaces the alert,
  silently. In MeshTrax, only switching off all its notifications, or
  blocking the sender, silences an SOS. On the phone, Android's Do Not
  Disturb still does until you let SOS alerts override it (MeshTrax's
  settings, under Notifications, open the place), and on an iPhone Focus
  and silent mode still can.
- **Pinned.** The card stays pinned in the chat, newest repeat first, with
  its time, until you dismiss it or its sender cancels it. On the map, an
  SOS is a red pin that moves with the repeats until you remove it; a
  cancelled one turns grey.

## Repeater status

How a group of repeaters stands, for example their batteries, from
whatever watches them. MeshTrax reads these and never sends one.

```
Repeater: A277 3.52V crit 2m | A377 3.48V vlow 40m missed=1 | AD77 waiting
```

- **One field per repeater**, separated by `|` or line breaks. A field
  starts with the repeater's name, one word, then, in this order:
  - **Volts**: the last reading, e.g. `3.52V`.
  - **Stage**: `ok`, `low`, `vlow` or `crit`.
  - **Age** of the reading: `2m`, `3h` or `2d`.
  - **`key=value` pairs** with lowercase keys.
  - **A note**: any other words.

  Any part may be missing. Volts, stage and age count only before the note
  starts; a `key=value` may also stand among the note's words.
- **Instead of a reading**, `waiting` (not heard yet), `unreachable` or
  `no reading` may follow the name.
- **Keys shown in words:**
  - `tx`: TX power.
  - `repeat`: `on` or `off`.
  - `trend`: e.g. `-12mV/h`.
  - `missed`: polls with no answer.
  - `next`: time to the next poll, written like an age.
  - `was`: the stage before.
  - `stage`: the last stage of an unreachable repeater.
  - `for`: another repeater's name.
  - `reading`: a rejected sensor value, never drawn as a level.
  - `label`: the sender's own name for the stage, hyphens for spaces.

  Other keys show as `key: value`.
- **Fields on their own:**
  - `page=k/n` when a status takes several messages. Each page is a card
    of its own, marked "Page k of n".
  - `dryrun=yes` when the sender only simulates what it reports, marked
    "Simulation only".

  Any other `key=value` field shows below the card. A field that starts
  with anything but a letter or digit, such as `+2 more`, shows as a line
  of text.
- **Required shape:** at least one field about a repeater. Without one,
  the message is ordinary text.

The card draws each repeater's battery from its stage: full and green for
`ok`, then amber, orange and red for `crit`. Volts are only written, as
the pack's chemistry is the sender's business. Waiting, unreachable and
no-reading rows are grey. A one-line "Repeater status" header sits above
the rows; notifications and reply previews sum them up instead: "Repeater
status: 2 critical, 3 waiting".

A field like `A277 3.52V crit 2m` takes about 18 bytes, so 4 to 6
repeaters fit one channel message.

## Weather alerts and reports

Weather bots send warnings, watches and reports as plain text; MeshTrax
shows them as cards, pins a warning until it ends or is cancelled, and
greys what is over. MeshTrax reads these and never sends one. The full
design is in [the weather proposal](proposals/weather-format.md).

```
Alert: Tornado Warning till 4:45 PM
Take shelter now. Norman, Moore
35.220, -97.440
expires=2026-11-18 16:45-06:00
wx=TO.W
id=K7Q2

Notice: Winter Storm Watch Fri-Sat
30-60cm above 1500m, gusts 80 km/h
expires=2026-11-21 18:00-07:00
wx=WS.A
id=WS31

Weather: KOKC now
t=14C|rh=82%|w=NW 18kmh g30
p=1012hPa falling|sky=overcast
id=OBS
```

- **Keywords.** `Alert:` is a notice marked as an alert; colour, pin and
  wording go by the level in `wx=`, never by the keyword, so a `Notice:`
  with `wx=TO.W` is a warning too. An `Alert:` without `wx=` is a general
  alert (boil water, road closed) and pins as a warning. `Weather:`, or
  `Wx:` on receive, is a report or forecast; it never pins.
- **Keys on a notice or alert:**
  - `wx=EVENT.LEVEL`: the two-letter VTEC event and the level, `W`
    warning, `A` watch, `Y` advisory, `S` statement. An event code
    MeshTrax doesn't know keeps its level and a warning triangle.
  - `id=`: 1 to 8 letters and digits. With the sender, what later copies
    update or cancel. Works on any notice, not only weather.
  - `act=new|upd|can|test`: `new` when left out.
  - `src=`: who issued it, shown under the card as "From NWS · relayed";
    without it the card says "Relayed alert". A relayed alert is not an
    official warning system.
  - `r=` (a radius) is kept and shown as sent; the map doesn't draw it
    yet.
- **A report's keys** (`t`, `fl`, `dp`, `rh`, `w`, `p`, `sky`, `vis`,
  `cloud`, `rain`, `snow`, `hi`, `lo`, `pop`, `uv`, `aqi`, `pm25`, `ltg`,
  `wave`, `sst`, `tide`, `stage`, `kp`, `sfi`, `sun`, `stn`) are kept as
  sent and shown as chips, converted to the reader's units: C/F,
  kmh/ms/mph/kt, hPa/inHg/mb, km/m/mi, mm/in, cm/in, m/ft. A value with no
  unit, or one MeshTrax doesn't know, shows as sent. A report needs at
  least one reading or an `id=`: "Weather: looks great, hike?" is plain
  text, and notifies as a message does. `id=` on a report
  makes a newer report replace it; `wx=` names an alert in force. A forecast
  gives its day as a when line.
- **Times.** `expires=` carries its offset from UTC straight after the
  time (`-06:00`, `+05:30`, `+05:45`); without one it is the phone's local
  time, and a date alone ends with that day. A zoned midnight is a time,
  not the end of a day.
- **Caps.** An alert with no usable `expires=` is a card that never pins.
  An alert counts as over 48 hours after it was sent, whatever `expires=`
  says. A report goes stale at its `expires=`, else at the end of its
  forecast's when line (the end of the day for a date alone, an hour
  after a start with no end), else 3 hours after it was sent; stale
  reports grey, never hide.
- **Saving bytes.** `Wx:` reads the same as `Weather:` and is 5 bytes
  shorter. A forecast that ends when its when line ends needs no
  `expires=`: leaving it out saves about 25 bytes, and every version
  that shows weather cards greys it at the same time.
- **Notifications.** Cancels, tests and reports never notify.

### Updates and cancels

An alert is its sender plus its `id=`, within 48 hours of its first copy;
a copy sent later with the same id starts a new alert. Without an `id=` a
message stands alone. Stored times can't order one sender's copies (the
check of sender clocks re-stamps one message and not the next), so two
rules hold:

1. **A cancel is final.** A cancel that counts ends that sender's alert
   for the 48 hours, whatever the times: a later `new` or `upd` with the
   same id doesn't bring it back, and an original that arrives late
   arrives already cancelled.
2. **Between updates, the newest stored time wins**, ties going to the
   later arrival. That is the only place time orders copies.

What each copy does, in each kind of chat:

| Chat | Copy | Effect |
|---|---|---|
| DM, room server | `new` / `upd` | The newest pins; older copies read "Updated" and grey |
| DM, room server | `can` | Ends the alert; every copy reads "Cancelled {time}" and greys; unpins |
| DM, room server | `test` | Its own card reads Test and greys; never pins; doesn't touch the others |
| Room member | anything | A plain card; never pins; its `act` is ignored |
| Channel, same name | `upd` that keeps or raises (same or later end, same or higher level) | As in a DM |
| Channel, same name | `upd` that weakens (earlier end, lower level), or `can` | Can't be verified: the copy before it keeps pinning until its own end, in full colour, and reads "Cancel from {name}, not verified" (or "Update from {name}, not verified"). The weakening copy's own card greys and never pins. A later copy that keeps the alert takes over, unmarked; a cancel's doubt stays |
| Channel, my own copies | anything | As in a DM: my own cancel counts |
| Channel, same name | `test` | As in a DM |
| Any chat | a `can` with no original loaded, or with no `id=` (plain notices too) | Its own card, greyed; never pins |

In a channel the sender is only a name, which anyone can use: a stale
warning is safer than a real one hidden by a fake cancel.

### Pinned bar

From the top: every SOS, newest first; then weather warnings (and
`Alert:` without `wx=`), newest first; then events, soonest first; then
notices, watches, advisories and statements among them, newest first;
then, in a room, the newest plain server post. At most 5 rows, so the
order keeps warnings on screen first. In a room only the server's own
posts pin, and no alert copy, report, cancel or test takes the
announcement slot. Dismissing an alert covers it across its updates; it
pins again only when an update raises its level.

**Known limit:** only the newest 200 rows of a chat are read for pins, so
in a busy chat an alert pushed out of them unpins early, as notices do.

## What MeshTrax also reads without the keyword

- `m:LAT,LON|LABEL|FLAGS`, the marker line of meshcore-open, Offband and
  older MeshTrax, as a Location.
- The position lines of MeshCore Solo firmware, as a Location. A live
  share `[LOC]LAT,LON` and a quick message's `loc: LAT,LON` are where the
  sender is, shown like My location; in a direct message a live share
  ends with the sender's name, which is left out. A waypoint
  `[WAY]LAT,LON LABEL` is a place titled with its label. The tag starts
  its line, in any case, and up to two lines of text around it come
  along. An `[SOS]` line stays text. MeshTrax reads these and never sends
  them.
- A message that is just coordinates, a `geo:` URI or a maps link, with up
  to two lines of text around it, as a Location. This is what the stock
  companion app, MeshCore One and the Google and Apple Maps share sheets
  produce.
- The text Google Calendar produces when an event is shared (title line,
  then `Oct 15  •  5 – 6 PM  •  View details & RSVP https://calendar.app.google/...`),
  as an Event. English month names only.
- A message that is just a `meshcore://channel/add?...` or
  `meshcore://contact/add?...` link, with up to two lines of text around
  it, as a card with a join or add button (Channel, Contact, Room,
  Repeater or Sensor, from the link's `type`). Inside a longer message the
  link stays a tappable join or import action.
- A room server's own post (sent with the server's `room.post` command) as
  an announcement card. With a type keyword it is that card instead.

## Byte budget

A byte is roughly one plain character; an emoji or an accented letter
takes 2 to 4. LoRa messages are small, so every extra takes room from your text.

A channel message has roughly 125 to 140 bytes for text, a direct message
158, a room post 150 and a room announcement (the server's `room.post`
command) 147. The type header costs 5 to 9 bytes, a position 22 plus a
1-byte separator, a when 10 to 30, an `expires=` 19 to 25. An event with
title, time, place and position needs about 60 bytes plus the title and the
place. Heading, speed and altitude on a My location add about 27 bytes, a
time (`at=`) 26. On a weather alert, `expires=` with its offset takes 30
bytes, `wx=TO.W` 7, an `id=` 4 to 11, `act=upd` and `src=NWS` 7 each, plus
a line break each; the proposal's tornado warning is 130 bytes, its cancel
87, and a short report about 83.

On a Nearby only channel a message takes 5 bytes less. The radio has no
zero-hop text command, so MeshTrax builds the packet itself, and the radio
takes no frame over 176 bytes from the phone; a longer one would never go.

---

# Drawings

A message can carry a small line drawing as SVG path data. MeshTrax draws
it. Any other app shows the text, and the path data pastes into any SVG
editor as the `d` of a `<path>`.

```
SVG:M10 50h70m-8-6 8 6-8 6
To the hut
```

A drawing is one ordinary text message, so it costs the airtime of any text
that long. There is no way to split one across messages. Other MeshCore apps
are welcome to draw these too.

## Rules

1. **Header.** The body starts with `SVG:`. MeshTrax sends no space after the
   colon. Readers accept any case and spaces or tabs around the colon, but
   the path data must start on the same line. Reply and mention markup may
   come before it.
2. **Drawing.** The rest of that line is SVG path data, exactly as in the
   `d` attribute of an SVG `<path>`: the commands `M L H V C S Q T A Z`, in
   either case. It means a path with `fill="none"`, stroked in the reader's
   pen color with round ends and joins. That convention is part of the
   format: SVG's own default would fill the path black and draw no line.
3. **Caption.** Everything after the first line is a caption, shown under
   the picture. There are two exceptions. A map line may come right after
   the path data; see [Map background](#map-background). And for path data
   that another tool wrapped onto more lines, a following line that holds a
   digit, and that still reads as path data when joined to the path with a
   space, continues the path. So a caption of numbers alone, such as
   `10 20`, is read as more path; give it a word.
4. **Path data only.** Readers never read markup from a message. `SVG:`
   followed by `<svg>` is ordinary text. That keeps what a stranger can send
   down to numbers and one-letter commands, with no loops, so the work a
   message causes grows only with its length.
5. **Not a drawing.** Path data that doesn't read, goes past a limit below,
   or draws no line (only `M` commands) makes the message ordinary text, so
   `SVG: coming soon` stays a sentence.

## Limits

These are part of the format, so that everyone accepts the same messages.
Past any of them the message is ordinary text.

| Limit | Value |
|---|---|
| Path data | 300 bytes, after joining wrapped lines |
| Lines | 2,000, counting each line a curve or arc is broken into |
| Coordinates | Finite, and within ±1,000,000, control points included |
| Caption | 200 bytes |

Curves are broken into lines this way, so that every reader counts the same
lines:

- An arc becomes one cubic curve for each quarter turn or part of one, split
  evenly. A quadratic becomes one cubic.
- A cubic becomes `ceil(40 × L / S)` lines, at least 1 and at most 64. L is
  the length of its control polygon: from the current point through both
  control points to its end. S is the longer side of the box around every
  point of the path, control points included.

## Drawing it

The path data only says what to draw. How it looks is up to the reader, and
MeshTrax users can change it under **Drawings** in the app settings, or
switch drawings off to see the code instead.

- y points down, as in SVG.
- Scale the drawing to fit, keeping its shape, with a margin. Lines keep
  their width whatever the scale. A line of zero length, such as `h0`, is a
  dot.
- MeshTrax's look is modelled on a green Apple II monitor: a screen of
  `#010A03` with faint scanlines, and a pen of `#33FF33` drawing 2 dp lines
  with a soft glow.

## Map background

A drawing can sit on a map, to mark where a boat is anchored, point at a
building or show the way to a spot. The map goes on its own line, right
after the path data and before any caption:

```
SVG:M55 33l8 8m0-8-8 8
map=16/36.9695/-121.9525/c
Anchored here
```

- **Map line.** `map=`, then the zoom, latitude and longitude separated by
  `/`, the way openstreetmap.org writes a view:
  `openstreetmap.org/#map=16/36.9695/-121.9525` shows the same place. The
  zoom is a whole number from 0 to 18, counting 256-pixel tiles. Latitude
  is within ±85.0511 and longitude within ±180, in decimal degrees. MeshTrax
  writes 4 decimals, leaving off trailing zeros.
- **Map type.** An optional last part of one letter: `u` for a USGS topo
  map, `c` for NOAA charts. No letter means the standard street map. A
  reader that doesn't know the letter shows the standard map. Readers
  accept any case.
- **Frame.** The map shows 400 × 300 map pixels at that zoom, centred on the
  point. Near 37° N that is 763 m across at zoom 16 and 191 m at zoom 18.
- **Coordinates.** Over a map, path data isn't fitted to its own size. Its
  numbers are places on the frame, 0 to 100 across and 0 to 75 down, one
  unit being 4 map pixels, with y down. Lines past the frame's edge are cut.
- **Not a map line.** A line starting `map=` that doesn't read this way is
  part of the caption, and the drawing has no map.
- **Showing it.** Show the map type that was sent where the reader has it,
  otherwise the standard map. MeshTrax fills the standard map with its base
  map where nothing is downloaded. The base map has no detail at street
  zooms, so there MeshTrax says the area isn't downloaded. Over a map,
  MeshTrax draws the lines in the pen color with a thin dark edge instead of
  the glow, and shows the map's credits under the frame, never over the
  drawing.

## How MeshTrax writes them

Other apps don't need to follow this. It's how MeshTrax keeps drawings
small.

- Whole numbers on a 0–99 grid, fitted to the drawing's bounds.
- Each command absolute or relative, whichever is shorter. Commands repeat
  without their letter, and a minus sign doubles as the separator.
- A tap is `h0`.
- A circle or ellipse is one arc from its rightmost point, ending 0.1 short
  of where it started, then `z`. The `z` puts the position back on whole
  numbers.
- An X is two crossing lines. A route keeps every point that was tapped.
- A line, arrow or route point started near a route's points, or near the
  end of a line, arrow or stroke, snaps onto it. A line that starts exactly
  where the one before ended carries on from it with no move, so an arrow
  on the end of a route costs no move at all.
- Finger strokes are simplified with Ramer–Douglas–Peucker, at the finest
  tolerance whose message still fits. Shapes and routes stay exact.
- **Over a map**, the user pans and zooms, then taps **Draw here**: the map
  snaps to a whole zoom step and a centre rounded to 4 decimals, so the
  frame they draw on is exactly the one every reader gets. Moving the map
  afterwards carries the drawing along with the ground.
- **Paste** reads a whole SVG file, but only one the user pastes on their own
  phone. MeshTrax keeps the visible paths, breaks them into lines and writes
  path data. Colors, fills and text don't travel.

## Examples

Bytes include the `SVG:` header, and `↵` is a line break.

| Drawing | Wire text | Bytes |
|---|---|---|
| Dot | `SVG:M5 5h0` | 10 |
| Line | `SVG:M10 10 90 90` | 16 |
| Rectangle | `SVG:M10 10h80v80H10z` | 20 |
| Arrow | `SVG:M10 50h70m-8-6 8 6-8 6` | 26 |
| Arrow with a caption | `SVG:M10 50h70m-8-6 8 6-8 6↵To the hut` | 37 |
| Circle | `SVG:M90 50a40 40 0 1 1 0-.1z` | 28 |
| Stick figure | `SVG:M58 18a8 8 0 1 1 0-.1zM50 26v34l-14 30m14-30 14 30M26 44l12 6 12-6 12 6 12-6` | 80 |
| X on a chart | `SVG:M55 33l8 8m0-8-8 8↵map=16/36.9695/-121.9525/c↵Anchored here` | 63 |
| Arrow on the street map | `SVG:M30 64l27-21m-7 1 7-1-3 6↵map=18/36.9643/-122.0177↵Meet at the carousel` | 75 |

## Byte budget

The header costs 4 bytes. That leaves 156 for path data in a direct message,
146 in a room post, and 144 in a channel for a sender with a 10-byte name.
MeshTrax keeps a direct message with a drawing to 158 bytes in all, so 154
for path data, because a longer direct message gets fewer send attempts. A
caption costs its bytes plus 1 for the line break, and a map line about 26
plus 1. A finger stroke costs 4 to 5 bytes a point, so a channel message
holds about 30 points, or about 25 over a map.
