# What's new in MeshTrax

Newest first. Unfamiliar words are explained in the [glossary](glossary.md).

## 1.16.1

- TRAX and channel posts go out while the map follows you with the speed panel up.
- TRAX on the mesh: pick On the mesh in the TRAX sheet to have the trip's map, list and tracks without leaving the regular mesh. Nothing is sent by itself: your location goes when a member asks or you tap Send my location now. Go off-grid at the trailhead.
- Trace there and back: Choose the way myself stops Pathfinder's trace, also one still out, and takes you to picking the repeaters.
- Stability fixes.

## 1.16.0

- Direct messages: a message starts only at a repeater that has proved it hears your radio and ends at one the contact hears now; a contact's phone names only the repeaters it hears now, so a move shows within about 2 minutes. A resend always goes as a new packet, so repeaters pass it on. A message waiting for a repeater asks again once a minute and goes as soon as one hears you.
- Sends take turns: one packet at a time, once the air has been quiet for about 3 seconds. Direct messages and requests go first, then channel posts, then photos, voice notes and TREX.
- Repeater and room logins go on their route, then the same route again, then a flood. Retry no longer floods first.
- Contacts: when contacts on your radio share the start of their key, MeshTrax warns you and removes the others on a tap: a direct message could otherwise go to the wrong one.
- Chats: an X beside Ask for the rest cancels a photo, TREX or voice note you don't want, and while a TREX or voice note sends, its row shows each packet's own repeats.
- Help others get the rest (opt-in): a phone that holds a photo, voice note or TREX can answer another phone's Ask for the rest, the nearest first.
- Trace: pick which of Pathfinder's ways a there-and-back trace goes out and comes back by.
- Repeaters: delete those not heard for a time you pick, in 48-hour steps, and see how many will go before you confirm. With Auto login on and a password saved, opening a repeater logs in by itself. Its settings have the owner's info.
- Radio: your own radio presets, and the Presets label no longer cut off. Node Settings rows in a clearer order.
- Telemetry: a tap on a location shows it on the map.
- Voice notes: sound quality is High by default, and a longer note drops lower to fit. Music that a note or a recording paused plays again when it ends.
- Search: a town on a border shows once, in the state or province it is in; addresses with the number after the street, Montreal's in English, and short street words.
- YouTube: a Short shows its cover, trimmed, and videos are sharper.
- Maps: right after the app starts, a TREX no longer says its map isn't downloaded when it is.
- iPhone: a swipe down on a chat's messages closes the keyboard.
- Every new text is in all 18 languages.

## 1.15.0

- Voice notes (experimental; Android, iPhone and Mac): record a short message and send it on a channel in a few radio packets, as a photo goes: about 7 seconds of speech in each, up to 5 packets. Turn them on in Settings, which downloads the voice models. Linux and Windows show a voice note and say to play it on your phone. A note that lost packets still plays what came.
- Photos and TREX carry their sender's name, so they no longer arrive from "Node beef" when the sender hasn't advertised. One filed under "Node beef" takes the name once it is known, and a sender blocked as "Node beef" stays blocked.
- Direct messages on a busy mesh arrive sooner: a message starts only at a repeater that has proved it hears your radio, goes again as soon as one is heard passing it on, and a receipt that comes late still counts.
- Chats: a path ends with its hop count, as in "via A277,BEEF (2)". A long-press on a message that came through repeaters has Copy path: one short line to send back.
- Chats: an expired notice or weather alert, a past event and a cancelled SOS fold to one grey line; a tap opens it. `expires=` takes a time alone, as in `expires=18:30`.
- Chats: a picture's bubble is as wide as the picture, and a long path wraps under it.
- Chats: a new event starts at the next 6 PM, tomorrow once today's has passed.
- TREX: a TREX in a chat says the states it passes through, its length and how far it is from you.
- Rooms: posts are no longer lost when the radio's clock runs ahead of the phone's, and Room users no longer lists two empty users.
- Room servers: Packet Forwarding shows only where the room's firmware still allows it (before 1.18). The switches show what the room has, read when the screen opens. A room's Guest Password is the one members log in and post with.
- GPS on firmware 1.19: TRAX keeps the radio's GPS awake until you leave. GPS sleep is in My location too, and Locate now wakes the GPS for a fix.
- USB on Android: plugging the radio back in reconnects; Android asks once more for access.
- Observers: Northern California's server is now cs.baymc.org, and MeshTrax moves you there by itself.
- Nearby only channels: a message too long for the radio fails at once, not after 30 seconds.
- YouTube: a link with a broken code no longer breaks the chat, and more Shorts show their tall picture.
- Every new text is in all 18 languages.

## 1.14.1

- Weather: alerts and reports from a weather bot show as cards. A warning pins at the top of the chat until it ends or is cancelled, a watch pins with the notices, and a report shows its readings in your units. An updated or cancelled alert says so. The format is in the [message format](message-format.md).
- Chats: tables. Start two or more lines with `|`, as in `|Day|Hi|Lo`, and they show as a table with the first line as its header. Columns of numbers line up on the right.
- Chats: a YouTube Short shows its tall picture. The link under a YouTube picture is the short one, with the start time when the link has one, and a tap still opens the link as it was sent.
- TREX: share one on a hashtag channel too. MeshTrax first says that anyone who knows the channel's name can read the route.
- TREX: a shared name can be about twice as long, and a longer one ends at a whole word with "…".
- TREX: Open on the card of a TREX you keep goes to the map, where you can follow it.
- TREX builder: after you change the path type, "Redo last stretch" finds the last stretch again that way.
- TREX builder: Return the same way works once. Tapped again and again, it doubled the route until the app stopped answering.
- TREX builder: a route that can't be found becomes a straight stretch, never an endless "Finding the way…", and a save that fails can be tried again.
- Every new text is in all 18 languages.

## 1.14.0

- TREX (experimental): routes to follow on a trip. TRAX are the tracks behind you; TREX are the routes ahead. Import a GPX file, or a zip of them (from Google Drive too), turn your TRAX track into one, or build one stop by stop on the map, on paved roads, dirt or hiking trails.
- TREX: follow one with the distance left and the next waypoint, from the end too, and turn around on the way. Off the route, MeshTrax says how far it is and which way.
- TREX: edit one (move, add or delete points, split and join), add waypoints and photos placed where they were taken, and export it as GPX.
- TREX: share one over the radio on a private channel. It arrives as a card to Follow, Save or Open. On the TRAX trip channel everyone can follow the same one, and each person's card says how far ahead or behind they are.
- Photos: ask for a photo's lost packets for a day, from its "incomplete" line too, even after the app was closed. A countdown shows when you can ask.
- Direct messages between MeshTrax phones say which of the other person's messages arrived, so one whose receipt was lost still shows as delivered when they write back. A flooded message gets its receipt by flood, so it shows as delivered sooner.
- Radios on firmware 1.19: see and set the radio's Bluetooth name, and find a renamed radio with the scanner's filter. Turn the buzzer on or off. My location shows the radio's own GPS: fix, satellites and the next fix. Let the GPS sleep between fixes to save power, in Settings, Location.
- Repeaters: a read-only login shows as read-only. With a saved password, Telemetry is in a repeater's long-press menu and its sheet on the map, with no login screen. Telemetry has a new look: the battery as a level, then each reading as a tile, the repeater's own first, then each sensor's.
- Check sends with observers: a switch for each region. A region where no observer heard 3 sends in a row is left alone and tried again after 48 hours.
- Chats: a YouTube link shows the video's picture; tap it to watch. App settings can turn the pictures off.
- My location and Point on map can carry a time, past or future, such as "meet here at 3 PM". Each reader sees it in their own time zone.
- A contact or repeater code with words beside it on its line shows as a card.
- "Keep MeshTrax running" asks once each time the app starts, not at every return from the map.
- Map downloads, and the photo model's, check for room first: one that won't fit doesn't start, and says how much it needs and how much is free.
- Trail routing for a big region no longer fails with "Out of Memory" while it installs.
- A radio that won't connect: App Debug Logging can be turned on, and its log read, from the first screen's menu, and the connection error stays until you close it.
- Connecting: on Android, tapping a radio the phone hasn't paired with asks for its PIN at once, as a dialog. A tap that can't connect stops and says why, and the next tap tries again. Auto-connect when the app opens, and reconnecting after the radio was out of range, keep trying as before.
- Every new text is in all 18 languages.

## 1.13.0

- Chats: pull down for the filters, All or Unread and Channels, People or Rooms. With the filters showing, pull down again to mark the chats shown as read.
- Pin up to 3 chats to the top.
- Give a chat its own icon: an emoji, an icon or a photo. It stays on your phone; nobody else sees it.
- Pick the colour of the unread count on muted chats in App Settings.
- Photos (experimental): a photo coming in shows as a card above the message box, with who sent it and a ring that fills as its packets arrive.
- Photos: the repair packet is on by default, so a photo still arrives when any one of its packets is lost.
- Photos: a photo waits while no repeater hears your radio, and goes on when one does, instead of sending its packets for nothing.
- Photos: stop a photo while it sends, from its long-press menu. While it goes, the line under it shows the packet going: its repeats, its check and who heard it.
- Photos: in an emergency, lift the wait between photos for an hour in Photo settings. Reactions to a photo attach to it.
- Direct messages between MeshTrax phones switch to MeshTrax sooner, and each one says which repeaters its sender hears best, so Pathfinder ends routes there. The MeshTrax counter counts characters.
- A path trace waits before trying again as long as traces really take, learned on your phone.
- Settings: see and set the radio's Bluetooth PIN.
- On a computer, a click on a message opens its path; a right-click, Control-click or long press opens its menu.
- Show on map from a repeater finds it even with the Repeaters layer off, and keeps it in view above its sheet.
- Every new text is in all 18 languages.

## 1.12.1

- **Update every phone in your group.** 1.12.0 and 1.12.1 can't read each other's TRAX locations, photos or requests.
- Direct messages between MeshTrax phones go as MeshTrax's own messages, with their own receipts, and reach contacts far away. A contact on MeshTrax shows an MT pill.
- Pathfinder picks each message's way by a short list of rules: straight to someone you hear directly, back the way their last message came, then its best route from a repeater you hear now, and a flood only last. A try no repeater heard doesn't count: the message waits until a repeater hears you. See [Pathfinder](pathfinder.md).
- Path trace is a sheet on the map. Pick a trace's repeaters yourself, by tapping or typing, and see how well each link was heard on the trace lines.
- Pick a custom path repeater by repeater, and choose Direct with one tap in the Routing popup.
- Repeaters: Ping and Show on map in the long-press menu.
- Nearby Repeaters shows how busy the radio channel is: the last 5 minutes, with the last hour as a tick.
- Tap a node or pin on the map for its details. Nodes are sized by zoom and by how much they matter, and a tap that covers several gives a list.
- Offline maps and the photo model can be kept on the SD card.
- Search shows the town and state under each result and finds UK and Irish postcodes, English counties and regions.
- Photos (experimental): phones that lost the same packets ask for them once between them.
- TRAX (experimental): TRAX mode is in the Chats and Map menus too, and someone on a newer TRAX version shows as "Update MeshTrax to see".
- A GPS reading that can't be true is refused, shown as no fix, and the radio's GPS is turned off and on.
- A muted chat shows a bell, and its unread count turns grey.
- Check sends with observers keeps track of which frequency the observers hear, and stops asking on one they don't.
- On Linux the window opens where and as large as you left it.

## 1.12.0

- TRAX mode (experimental): one tap takes your group's radios off the regular mesh for a trip, and one tap brings them back. Every member's location goes to the trip channel with the trail behind it, up to 48 hours back. Ask their radio finds a member even with their phone off. How TRAX works opens when you switch.
- An SOS repeats until you cancel it and always alerts. On Samsung phones, MeshTrax shows how to let SOS alerts through Do not disturb.
- Photos in channels (experimental; Android 64-bit, iPhone and Mac): a photo goes as a few radio packets, and an AI model rebuilds it on the phones that receive it. Faces are blurred before it's sent. Subject only and Auto crop send just what matters.
- Regions: a channel's messages can travel only through one area's repeaters.
- Routes on the water: with NOAA charts downloaded, plan a boat trip offline and see what blocks it.
- My location is one button for the GPS and for who can see where you are. The map follows you with your speed, heading and altitude, and a location you send can carry them too. Locations other apps send as loc:, [LOC] or [WAY] show as cards.
- One page adds a contact or a channel: paste, type or scan a link, a key, a contact card or a #hashtag. Copy a contact as a link or as text.
- Direct messages stay on a route that works instead of flooding after one miss, and MeshTrax opens DMs and counts ACKs that the radio drops.
- A channel message shows as delivered only when a repeater passed it on. When only one repeater carried it, it goes once more.
- Repeaters get a status card, every command in the help, and Repeat On/Off chips.
- Messages can have bulleted lists, and code text has its own font.
- The App Debug Log keeps its lines after a restart or an install.
- On Linux, messages pop up and play an alert tone.

## 1.11.0

- Line of sight and radio reach, offline: see whether two points can hear each other, or how far your radio reaches and who is in range, from the downloaded contours. It works below sea level too, from Death Valley to the Salton Sea.
- Navigate a route inside MeshTrax, or hand it to another app from the route sheet.
- Check sends with observers (optional, off by default): MeshTrax asks an observer server you pick whether your channel messages were heard, and doesn't send them again for nothing.
- Contacts get a nickname, a full name and a note. Share a contact from the + tray; a contact posted in a chat shows as a card. A deleted contact stays deleted, and adverts with a bad signature are ignored.
- A direct message is never stuck: with no repeater near, it fails within minutes so your next messages go.
- A message your radio held for hours says when it was sent ("sent 2:00 PM by its clock").
- With the radio's GPS on, your dot turns grey ("Last known · 2:02 PM") once the GPS stops giving new positions.
- The Chats tab counts unread messages. A chat you are reading further up stays put when messages arrive. Day headings and the NEW MESSAGES line are drawn as a wave.
- The @ list offers the people in the chat first, with their nicknames, and typing @ no longer closes the keyboard. Replies and reactions to posts from days ago land on them.
- The map: search is a map button, full screen fades the buttons, a layers sheet, and the map keeps its view and opens on your GPS position. Search lists the nearest places of a kind and which way each one is.
- Install maps from a drive. Offline maps opens on Maps; Manage repeaters gets a Heard window and sorts by hops.
- Settings show the radio's firmware, and About shows the build number. Short map links no longer go online to find their position.
- On Linux the app no longer crashes on close.

## 1.10.2

- QR scanning works again on Android, with the camera and from a photo.
- The route panel on the map is a sheet: pull it down to a bar, up for the height profile and options, or all the way for the directions. Wide screens get a side panel.
- A chat opens showing its messages, and on your oldest unread message even when it is far back.
- Logging in to a repeater or room no longer waits a minute per try: each try waits one round trip over the distance to it.
- A GIF, your position or any other card can follow a mention: the "+" stays while the box holds only the mention.
- Manage repeaters keeps the filter or sort you chose and shows it as a chip under the search field; the chip's cross clears it.
- On Linux, Windows and Mac, the app reconnects to your USB radio at startup and after it is unplugged or restarts. Linux shows the radio's name in the port list.
- On iPhone, Back up this radio, Restore this radio, Export database and the Pathfinder backup and restore open the file dialogs again.
- Google Play no longer requires USB host support, so the app reaches phones and tablets without it.
- On Linux the app runs on XWayland where there is one. Flutter 3.50's Wayland support can freeze the window on a resize; `GDK_BACKEND=wayland` still forces Wayland.

## 1.10.1

- Channels opened from Chats show the NEW MESSAGES line again and start at your first unread message. The Chats list previews the newest unread message, and repeats of your own messages no longer count as unread.
- Places search finds parks such as Yosemite, Redwood and Mojave by name.

## 1.10.0

- Trail routing on Android and iOS: plan routes offline on paved roads, dirt roads and trails, with time, climb and a height profile. North America to start.
- Points of interest: search places, addresses and coordinates offline, with Wikipedia text and photos. California to start.
- Parks on the map, route shields and a roads legend.
- Positions in seven formats, including UTM, MGRS and Maidenhead.
- Every screen in all 17 languages.

## 1.9.8

- Map downloads work again on Windows: a region failed with "Download failed" and a page of text instead of installing.
- If a region still shows as failed, cancel it and download it again.
- A failed download now shows a short error code instead of a web page.

## 1.9.5

- Drawings in messages: sketch, or use shapes, routes and X marks, even over a map.
- A built-in base map down to towns. Online tiles are gone: download a region for detail.
- Health check in Settings fixes settings that could work better.
- Missed messages stay unread with a divider; tap a reply's quote to open the original.
- Sends no longer stick on the clock; a failed send no longer shuts out a route for good.
- Paste or scan contact cards, Select text on phones, and dates that follow your system.

## 1.8.1

- Fixes a problem where messages could disappear after updating to 1.8.0 if the app was closed during its first start. Your messages were never deleted: this update brings them back automatically.

## 1.8.0

- Offline maps: download areas, with hill shading, trails and charts.
- Pathfinder: smarter DM routing that learns your mesh.
- New message types: Location, SOS, Event and Notice, plus markdown and link cards.
- Rooms: announcements, sharing and a better post order.
- See and control who can see your location.
- MeshCore firmware 1.18 support, all strings translated into 17 languages, and smoother scrolling.

## 1.7.50

- Room chat overhaul: replies, mentions, roles, announcements and admin tools.
- Rooms learn their route again by logging in; room passwords remembered.
- Reply quotes show the full original post and jump to it.
- Backup and restore: works with older firmware, choose radio-only or full restore.
- Routes keep their repeater-code size (1 or 2 bytes); new "Forget all routes" action.
- Repeater routing dialog fixes and realistic command timeouts.
- Wi-Fi (TCP) connection stays alive in the background and reconnects when you return to the app.

## 1.7.40

- Full radio backup and restore.
- Bluetooth: connection status shown in chats, more reliable auto-reconnect.
- Warns when your phone may put MeshTrax to sleep in the background.
- Faster contact sync on reconnect (optional).
- Send GIFs as Giphy links (optional).
- Smarter route display when two repeaters share the same short code.
- Transmit power can be set as low as -9 dBm (dBm measures radio power: lower saves battery but reaches less far).
