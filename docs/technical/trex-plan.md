# Trex: plan

> **What this is:** The plan for Trex in MeshTrax: lines to follow, imported from GPX files, saved from your TRAX track, built on the map, or sent over the radio. It covers importing, the Trex list and layer, following a Trex, exporting GPX, the editor and builder, sharing over the radio, photos on a Trex and groups for a trip. What is built is listed under Status. It takes over from the closed saved-routes plan (#242), whose useful parts are folded in here.

## Status

On master since 2026-12-07 (venamartin/meshtrax#517), first released in 1.14.0 as experimental. Its database is v13, and a phone that has opened it can't go back to 1.13.0's v12.
- **Built for R1:**
  - `traxtrex` (GPX in and out, the stored line)
  - `traxlos` heights along a line
  - the v13 tables, the store, import, export and the heights queue
  - the Trex screen and sheet
  - the Trex layer and the active Trex on both maps
- **Built for R2:**
  - the matcher (`TrexMatcher`), which keeps going forward and takes the way back only when it's clearly nearer, so an out-and-back on one road works
  - progress and the next waypoint (`TrexFollowService`), and the radio asked for its position every 10 s while a Trex is followed
  - the progress bar over the Node Map, red while off the Trex
  - Follow reversed and Turn around, with your spot on the profile
  - the off-Trex warning (vibration and notification after 30 s more than 100 m off; "Back on" within 75 m), with a switch in the sheet
  - the map coverage line in the sheet: map and contours missing along the Trex
- **Built for R3:**
  - Save my track as a Trex, from the TRAX sheet while TRAX mode is on (there is no sheet for your own dot)
  - the editor: pick a point and tap where it goes, tap the line to add one, Start here, End here, Split here, Delete point, long-press for a waypoint, join another Trex, undo and redo, and a question before leaving unsaved
  - Edit in the Trex sheet and the long-press menu
- **Built for R4:**
  - the builder (New Trex on the Trex screen): tap stop by stop; each stretch Paved, Dirt or Hiking through offline routing with the route sheet's options, or Straight (dashed); straight where there's no routing data, saying so; Back to start, Return the same way, undo and redo; the length, the climb from the contours and what's off paths as it grows
  - Save as Trex on the route sheet's found route: its destination a waypoint, the routing data's credits as its source
  - a built Trex keeps its line and which of its edges are straight, not its stops, so it edits afterwards point by point, as any Trex
- **Built for R5:**
  - kind 5 in traxproto, and what its packets hold in `traxtrex` (`trexBodies`, `readTrexBodies`): line, waypoint and straight parts, one a packet. The packets themselves, the repair packet, the retry count and putting them together are traxdtp's since 2026-12-07 (`trexLayout`, see below). The test set's 95 Trex take 2 to 9 packets with the repair packet, 3.4 on average
  - `TrexMesh` (`lib/services/trex_mesh.dart`), outside the photo gate, so every phone shares and receives Trex: Share in the sheet picks a private or hashtag channel (never Public; on a hashtag channel it first says that anyone who knows the name can read the route), says what it takes and sends at a photo's pace and checks; packets coming in from the live frames and the radio's log are put together by `DtpMesh`, as a photo's are, and a Trex that came whole is filed as a chat row whose card shows the line, its length and waypoints, "Packet 2 of 5" while it goes, and Save
  - 1.13.0 drops kind 5 quietly, and so does 1.12.0
  - asking for missing parts: channel request kind 2 with traxdtp's body (`DtpRequest`), from Ask for the rest on a strip above the composer, under the photo's rules: only once parts are known lost, after a short random wait, leaving out what someone else asked for, and again after a rest; the sender gathers the asks and sends just those parts again, each a new copy
  - the repeats and Delivered tick on the sender's row, as a photo's (`PhotoRepeats`, `recordOwnRepeats`)
  - on MeshCore frequencies a Trex through repeaters counts against the same waits as a photo (`photo_rules.dart`): they share the air
  - Open on the map before saving (`TrexPreviewScreen`)
  - the trip's Trex: one that comes in on the TRAX trip channel offers Follow (saved and followed); on the map, a person's card says how far ahead or behind you they are along the followed Trex
- **Fixed after the UX review, batch A:**
  - followed from the end, the arrows point the other way and the flags swap ends
  - only a live position counts: not connected, GPS off or a position gone old says so on the bar ("Last known 13:42: …") and never warns
  - off the Trex, the bar and the warning say which way back ("240 m off the Trex · it's to the S") and the map draws a dotted line to its nearest point
  - Follow on a trip's Trex that's already saved follows the saved one; Saved comes from the store, not the card
  - while following, Share is the main button and Stop following the last; Stop following and Turn around close the sheet and offer Undo
  - tapping the progress bar opens the sheet without moving the map
  - no orange (TRAX's colour) among the Trex colours; indigo instead
  - arrows drawn wider on a light edge
  - EXPERIMENTAL on the Trex screen and sheet
- **Fixed after the UX review, batch B:**
  - straight stretches stay straight: `TrexLine` marks which edges run straight, and import (a route), the builder, every editor step (an added point splits its edge, a deleted one leaves one edge, straight if either was; Join adds a straight edge), reversing, the database (`straight`) and the radio (a straight part) keep them. They're drawn dashed everywhere, and the sheet says "3.2 km off paths"
  - the bar: the Trex's name small, then "37 km to go" (or "1.4 km off the Trex") big, then the next waypoint ("618 m to V0702 Spring") or the way back; numbers are never cut off
  - the sheet: Follow, Follow from the end, Share (and Show on map from the list); Edit, Rename, Colour, Export GPX and Delete in a ⋮ menu, the list's long-press menu; the caveat right under the buttons
  - Follow from the list goes to the map, where the bar shows; Follow in the long-press menu says "Following …"
  - How Trex works: a guide from the info button on the Trex screen and from the empty list, which also says "Trax are the tracks behind you. Trex are the routes ahead of you."
  - the editor: 48 dp handles, fewer as the map zooms out, a near miss picks the nearest one; the ends shown by a flag and the finish, here, in the builder and on the list's pictures, not by green and red; Split says it saves your changes
  - the builder's way to go labelled Paved, Dirt, Hiking and Straight, and not offered without routing data
- **Fixed after the UX review, batch C:**
  - a Trex that doesn't all arrive in its 20 minutes stays in the chat's strip for an hour as "Trex from Alex didn't all arrive (3 of 5)", until put away
  - a Trex of mine not sent says why ("Not sent: not connected to a radio") and has Send again while its packets are kept, every packet that went before going as a new copy
  - Trex in a private or hashtag channel's attach tray: pick one and share it there
  - a waypoint tapped on the map opens its own sheet: its name, how far along the Trex, its note, and Open the Trex
  - Show on map from the Trex list goes to the map through `MapScreen.show` (`MapFocusTrex`), so a list opened from a chat opens a map, not the chat again; without a radio, the map without one under the list shows it
  - the sheet's readouts don't repeat the facts line or the profile: only the descent
  - the waypoint icons have names, and a camp is a tent, not a second house; the colour sheet has a title and named colours; Select all; import names the files it couldn't read; the name dialog selects the name and won't save an empty one; "Waiting for a position from your radio's GPS" says what it needs
- **Built for R6:**
  - `TrexPhotoRows` (v13, still unreleased, so in the same schema) and a cover on `TrexRows`; the pictures are 1600 px JPEGs from `image_picker` in files/trex_photos/, left out of Android's cloud backup and device transfer and kept out of iCloud. Thumbnails aren't stored: Flutter decodes the picture small where it shows one
  - Add photo in the sheet's Photos strip: take one or pick one, then where it was taken (from its EXIF GPS, read by traxtrex's `jpegGpsPosition`, when it still has one), where the radio is, or a point picked on a map of the Trex (`TrexPlaceScreen`), and a caption
  - a photo's own screen: zoomable, with cover, caption, move and delete in its bar; after a restore, "Photo not on this phone"
  - the followed Trex's photos as small pictures on the map; a cover photo on the list's card (batch E: from zoom 14, with the line over the cover)
  - Export asks GPX only or GPX with photos (a zip, each photo a `wpt` linking to photos/), and importing that zip brings the photos back, so it is a real backup
  - an edited line places its photos again; a deleted Trex or photo takes its pictures off the phone
  - not built: `ACCESS_MEDIA_LOCATION`. Android may take a picked photo's location out before MeshTrax sees it (the system photo picker), so "where it was taken" needs checking on a phone; where you are and the map always work
- **Fixed after the second UX review, batch D (photos not lost):**
  - a photo taken in MeshTrax is kept in the phone's photos too (Pictures/MeshTrax on Android, through the `saveToPhotos` the photo viewer uses), so the app's copy isn't the only one
  - Delete says how many photos go with the Trex
  - Trex photos move to a new phone in an Android 12+ device transfer (no quota there); they stay out of cloud backup. Android 11's rules can't tell the two apart, so there they stay out of both
  - importing the backup zip after a restore: the Trex is already kept, so it's skipped, but its photos come back to it ("2 photos brought back"), each missing picture under a new file name so it shows at once, and any photo it hasn't got is added
  - Export with photos links only the photos it puts in the zip, so one missing on this phone doesn't come back as a stray waypoint
  - "Where I am" is offered only when the radio's GPS is on and fresh, not for an old or typed-in position. The first choice is where the photo says it was taken; a photo just taken without that, where you are; one picked without it, the map
  - Back from the map comes back to the question with the caption kept, and a tap outside it doesn't throw the photo away
- **Fixed after the second UX review, batch E (the photo look):**
  - the photo screen's actions are labelled buttons under the photo (Show on the card, Caption, Move, and Delete in red), not bare icons in its bar
  - photos on the map show from zoom 14 in (`trexPhotoMinZoom`), so zoomed out they don't hide the line; tapped, a photo opens its sheet (`TrexPhotoSheet`: the picture, how far along, Open photo, Open the Trex) with the photo in view above it, as a waypoint does
  - a split moves each photo to the part it is nearer (`splitPhotos`), the cover with it; a join, once saved, copies the joined Trex's photos that are on the line now (`copyJoinedPhotos`), as the joined one stays a Trex of its own
  - in the sheet, the photos come after the waypoints; with none, it's an Add photo button, not an empty strip
  - the card draws the line over its cover photo, with a white edge, so its shape and colour still show; a picture not on this phone shows as a plain picture icon, not a crossed-out camera, and the card shows just the line
- **Fixed after the second UX review, batch F (polish):**
  - words: "Where was it taken?" is answered "From the photo"; "Use as cover" and "Cover photo"; one name for the backup, "Export GPX with photos"; the place question's button says Next when the map comes next
  - the guide has a Photos step, and the first photo added says where its backup is
  - a photo's `wpt` in Export GPX with photos has its `time` and, for the cover, `type` "cover"; imported, a photo keeps its date and the cover comes back. The photo screen and sheet say "added" with the date and year
  - Share says the notes and photos stay on this phone
  - followed from the end, the photo strip runs from the end and the photo screen and sheet count from it
  - the radio gone mid-follow leaves the bar's numbers greyed as last known: "Radio not connected · last known 13:42"
  - the place map shows the waypoints, to place a photo "at the spring"
  - a screen reader hears each thumbnail as "Spring, 15 km along"
  - not done, device-only: a camera shot lost when Android stops MeshTrax while the camera is open (`retrieveLostData`), and how long a big Export GPX with photos zip takes to build with no progress shown
- **Fixed after a code review (review 3):**
  - packets: a Trex of more than 8 segments has its shortest gaps joined, straight across, to share, and one that turns between paths and straight too often to fit at all (hundreds of segments) goes as paths all along; the grid byte stops at 255 m, so a very long line arrives whole; a share is at most 16 parts (`trexMaxParts`, what a parts request's mask can ask for), and the last waypoints that don't fit are left out, as the share dialog says; a waypoint's GPX symbol goes as the icon it shows as ("Flag, Blue" as a Flag, `trexSymbolOf`), not as a plain pin; parts whose index or count make no sense are turned away instead of throwing; an import of more segments than `maxTrexPoints` allows stops thinning when it can't go further
  - store: the backup matches a photo by place and the time it was added, each kept photo once, so two at one spot both come back; a kept Trex is also known by its line as its GPX imports again (`reimported`), so a built or edited Trex's backup comes back to it, not as a copy; heights worked out for a line an edit has replaced are worked out again; a Trex's packets are saved before its chat row, so its card can read them
  - editor: a waypoint keeps its GPX symbol unless another is picked; any edit (Undo, Redo, Delete) ends a waypoint's move
  - map: Show on map from the Trex list goes to the radio's map under it even with the radio gone; a waypoint tapped in a Trex's sheet goes above the sheet; Save in a received Trex's preview no longer needs its chat card, which a busy chat may have scrolled away
- **Tried on the Android emulator (2026-12-05, a Pixel 9 on Android 16, over an install of 1.12.0, no radio):** the database upgrade, importing Martin's 60 files at once (95 Trex in about 2 s), again (95 already kept) and as a zip, the list, a sheet, Show on map, Follow, the editor, the builder and Export GPX's share sheet all work; with California's maps and contours downloaded, heights come within seconds. What it showed, fixed:
  - Android's file picker names a GPX file "x.bin" (it has no type for GPX), so a Trex's source read "x.bin": a file that reads as GPX is kept as "x.gpx"
  - over a map, a Trex's sheet stands half the screen at most and scrolls (`_openTrex` in both maps), so the Trex stays in view above it; it covered 70%, and all of the map for a Trex of many waypoints
  - a single point fitted with padding (`FlutterMapRenderer.fit`) is placed for the zoom the map gives, not the zoom asked for: with no map downloaded the zoom stops short, and a waypoint tapped in the sheet landed behind it
  - the builder's four ways (Paved, Dirt, Hiking, Straight) fit one line on a phone; "Straight" broke in two
  - waypoints showed on the map only for the followed Trex, so one tapped in another Trex's sheet moved the map there with no pin to show it: the Trex whose sheet is open (`opened` in `trexOverlays`) is drawn in full colour with its waypoints, whether or not the Trex layer is on, until its sheet closes
  - a waypoint in the sheet opened from the Trex list did nothing: it goes to the map as Show on map does, with that waypoint in view above the sheet (`MapFocusTrex.waypoint`, `TrexStore.show`)
- **Fixed after a review of the whole branch (review 4):**
  - Export GPX saves through the file dialog on Linux as on Windows: share_plus can't share a file there, so it always said "Not exported"
  - the off-Trex warning counts only once a position has been on the Trex (`OffTrexWatch`): Follow at home warned 30 s later, and so did every start with a Trex still followed. And it comes while stopped: the service asks again when the 30 s are up (`dueIn`), where it only looked when a new position came
  - a trim takes the waypoints nearer the part cut off, as a split does; photos stay, as nothing deletes a picture unasked
  - a split is one transaction (`TrexStore.split`); a join undone before Save no longer brings the other Trex's photos (`TrexEditor.reached`)
  - a second Save as Trex of the same thing says "Already in Trex"; a deleted Trex chat row stops going and takes its packets file; heights worked out again as unknown clear the highest and lowest in memory too
  - speed with many or long Trex: a line's runs and map points are made once (`TrexLine.runs`), the list listens for the radio's position only and keeps its distances, and the sheet's coverage walks the line once (`TrexLine.evenly`)
- **A walk through every flow on the emulator (2026-12-05, a debug build, so layout overflows would show and be logged; none were):** the guide, import, the list (sort, search, select, delete), a sheet, Show on map, colour, rename, Follow, the editor (move a point, add a waypoint, Join, leave unsaved), the builder with trail routing, a photo from the phone's photos (placed on the map, cover, the photo screen), Export GPX with photos, 1.3x text and the phone held sideways. What it showed, fixed:
  - the editor's Join list ran under the status bar (no `useSafeArea`)
  - a Trex with no contours under it read "at least 0 m climb": it says no climb
  - the list's search took the keyboard back each time a sheet closed, and Import sat over the keyboard: the search lets go on a tap outside it, and Import hides while the keyboard is up
  - the builder's and editor's cards spanned a phone held sideways and covered the map: they stay 420 wide; the builder moves the map when its card covers the stop just added; a built Trex starts where its first stretch starts, where the flag stayed on the tap; after a Join the editor shows the whole line
  - held sideways, Show on map fitted the Trex into almost nothing and showed all of California: the room left above the sheet is measured on the map (`trexFitAboveSheet`)
  - the smaller things, fixed after: "at least" is said only where part of the Trex has no heights; the followed Trex's arrows stand 160 px apart at the map's zoom, where 20 of them ran into one chain zoomed out; in the editor a waypoint on a segment's end stands above its flag, and waypoints are over the handles, so they can be tapped; the Join list is nearest the line's end first, with how far each is and a search; the sheet's Download links open Offline maps on the region the Trex is in
  - left as it is (Martin, 2026-12-05): on Android a photo picked from the phone's photos comes without its place, as the system's photo picker takes it out, so "From the photo" is never offered there and the photo is placed on the map
- **The test app (2026-12-05):** built with `trexTest` as an arm64 APK. Checked on the APK: package `com.vena.meshtrax.trex`, the name "MeshTrax TREX", the debug key, and every provider and permission under the new package, so nothing clashes with MeshTrax. On the emulator it installed beside MeshTrax and started empty. Inside the app the title still reads MeshTrax. On Martin's go it went on both of his Android phones over USB, beside MeshTrax 1.13.0, which stayed as it was on each. The branch took in master at 1.13.0 that afternoon (one conflict, in the map screen's focus), so the test app reads 1.13.0 too; that build, with the icon and the first screen's menu, went on both phones on Martin's go. It came off both phones on 2026-12-07, once Trex was in MeshTrax itself (as UMBUNTU 1 reports Martin's words: "we don't need it anymore"), and its build switch left the Android project with the review's fixes below.
- **On screen the name is TREX** (Martin, 2026-12-05): in capitals, as TRAX is, in every text, the default name of an unnamed one and the file a whole export makes. Code, file names and this plan keep "Trex".
- **The TREX icon** (Martin, 2026-12-05): as TRAX has its boot print, TREX has the circles and dashed lines from the app icon's background. The small icon is the figure's first four circles as a zigzag (`trexIcon`, `lib/helpers/trex_icon.dart`), since all seven blur at menu size, and it's everywhere TREX had the stock route icon: both menus, the sheets' headers, the chat card, the dialogs, the empty list. It's a one-glyph font, so it goes wherever an icon does. `tool/make_trex_icon.py` draws the font and the layers picture.
- **TRAX's title is "TRAX"** (Martin, 2026-12-05), not "TRAX mode", so the two menu entries read TRAX and TREX. The title is one text (`trax_title`), so the TRAX sheet's heading while it's off, its start dialog, its chat card's top line, the icon help and Android's notification channel say TRAX too. Sentences keep "TRAX mode" ("TRAX mode is on"). English only until the translation pass.
- **Trex's messages with a button** (Undo, Open) close by themselves after 6 s (Martin, 2026-12-05). The Material package keeps a message with a button until it's dismissed, and the rest of the app still does.
- **A waypoint's note that only repeats the Trex's notes isn't shown** (Martin, 2026-12-05): some files put their copyright on the track and on every waypoint, and the one at the bottom of the sheet is enough. `Trex.noteOf` decides, for the sheet's waypoint list and a waypoint's own sheet: nothing for a note that is the Trex's notes, or one of their lines, or just the waypoint's name. The note stays kept, so the editor shows it and Export GPX writes it back.
- **Sending and receiving moves to a shared package, `traxdtp`** (Martin, 2026-12-06; "data transfer protocol"). Photos and Trex each have their own packet layout, their own way of putting packets together and their own ask-and-answer rules, and a Trex's Ask for the rest is the simpler copy: it can be tapped while packets are still coming, asks for everything not here, doesn't wait and overhear, and asks once only. Decided:
  - one pure-Dart package holds the layout, putting packets together and the rules, for any MeshTrax kind; the image coding stays in `traxpix` and the line coding in `traxtrex`
  - one layout on air, the photo's as 1.13.0 sends it, so photos don't change; a Trex moves onto it (at most 15 parts, 150 bytes of body, a 1-byte id), which replaces the header and repair packet in [On air](#on-air) below
  - photos first, on master, by UMBUNTU 1; then this branch takes master and `TrexMesh` becomes a thin user of the package. Until then a Trex is shared as built
  - the go for this branch's step is given (Martin, 2026-12-06: "When traxdtp is done, go ahead and incorporate it"): once it is on master, merge master in and move Trex onto it, as local commits here. It doesn't cover a push or an install on a phone
  - **done here, 2026-12-07**, after traxdtp reached master (venamartin/meshtrax#514): master is merged in and Trex is on the package.
    - `traxtrex` keeps only what a Trex's packets hold (`trexBodies`, `readTrexBodies`). Its own header, repair packet, retry byte, same-packet check, `TrexAssembly` and parts request are gone; `trexLayout` is traxdtp's layout for kind 5 at version 1
    - `TrexMesh` is a thin user of `DtpMesh`: it files what comes whole, sends mine, and shows the strip. Its own record of what it sent, its answers and its ask are gone
    - since voice notes (2026-12-12) the chat side is shared too: `DtpChat` (`lib/services/dtp_chat.dart`) files what comes whole, sends mine at a photo's pace and waits, counts the repeats and the Delivered tick, and keeps the strip, Send again, Ask for the rest and put-away; `TrexMesh` and `VoiceMesh` each give it their layout, request kind, row text and store
    - a Trex's packets keep the photo's times (`PhotoMesh.rules`, one place for both): 20 minutes to come together, the rest can be asked for during a day, 6 rounds of answers
    - on air a Trex now has a 6-byte header (9 before), 150 bytes of body (147), at most 15 parts (16) and a 1-byte id (2). Its parts are coded as before. The test set: 2 to 9 packets with the repair packet, 3.4 on average; the line still within 10.00 m at worst; one packet lost rebuilt in 225 of 225 tries (built and read back on this PC, not sent over a radio)
    - the strip's Ask for the rest is the photo's (`DtpAsk`, one widget for both), with "1 lost" beside the count; a Trex that didn't all arrive in its 20 minutes says so for an hour, can still be asked for, and can be put away
    - the chat row's text has no "#" before the id, as a photo's (the chat drew "#3a" as a hashtag channel)
    - the Trex kept for chat cards on the two test phones are in the old layout and say they can't be read; saved Trex are untouched
  - **kept across a restart** (Martin, 2026-12-07: "Yes, keep them"): what is still coming in, what came whole, what this phone sent and its next id outlast a restart of the app, as a photo's do. So the rest of a Trex can still be asked for after the app was closed, and a sender still answers for one it sent before.
    - the keeping moved out of `photo_mesh.dart` into `DtpMesh` (`lib/services/dtp_mesh.dart`), which any kind switches on by naming a file; `PhotoKept` became `DtpKept`. Photos keep theirs in `photo_packets.json` as before, in the same format; a Trex's go in `trex_packets.json` beside it
    - not kept: a failed send's "Not sent" line and its Send again (the row stays marked not sent), and which incomplete Trex were put away, so one put away comes back to its strip for the rest of its hour
- **A review of what went onto master unreviewed** (Martin, 2026-12-07: "Yes, review it", then "Yes, fix them"): the on-air coding, the states on the list, the move onto traxdtp and the keeping across a restart. Ten findings; nine fixed, one left as it is:
  - a Trex whose line has no points (only a tampered app sends one) was filed, and Open on its card threw: it's turned away as unreadable
  - a blocked sender's Trex showed its strip and was kept: it has no strip and is dropped, as a photo is
  - Share was offered on a radio whose firmware can't carry a transfer (older than 1.15): it says so, and the rule has one home for photos and Trex (`DtpMesh.radioSupported`). What such a radio answers was not tried
  - Send again showed no sign until the first packet went: the row says "Waiting to send" at once, on a first send too, and a second tap does nothing
  - a Trex that came whole but can't be read vanished from its strip: it's filed quietly, and its card says it can't be read. One of a later packet version is still not taken in at all
  - the 10 m bound's drift on long north to south runs is written down (above and in `simplify`); the coding is unchanged
  - the test app's build switch is out of the Android project
  - the chat tray's TREX tile has TREX's own icon
  - a failed read of the states file is logged and tried again when next asked for
  - left as it is: a received Trex whose row is deleted stays remembered, with its packets' bodies, in `trex_packets.json` for up to a day and 20 minutes, so a late copy of one of its packets starts nothing. A photo's is the same, and changing it means changing traxdtp for both
- **A Trex's line on air, after an audit of its coding** (Martin, 2026-12-07: "Yes. Do 1-4"):
  - every point is within 10 m of the line as it arrives, the rounding to the grid counted. Before, the line was thinned to 10 m and then rounded, which could put it 15.7 m off
  - a line that needs more than 8 packets goes at the finest tolerance that fits. Before, the tolerance grew by 1.5 and stopped, on average 1.26 times coarser than needed
  - waypoints go on an 8 m grid of their own, so they stay put on a long Trex. Before, one landed 31 m off on a 600 km line
  - a part of a type a reader doesn't know is skipped, so a later version can add parts; the packets are version 1
  - measured on the 95 test Trex: 195 line packets (198 before), at worst 10.0 m off (13.8 before), 2.0 m on average
  - the finest stays 10 m: a true 12 m would take 12% fewer packets, but in a test of hiking switchbacks it drew ones with 15 m legs as a straight line up the slope
  - measured and left alone: the step code is within 6% of the best a code of its kind can do
- **Places on the list:** a Trex's card says its states, in order from its start (`trexPlacesText`, `lib/helpers/trex_places.dart`).
  - the states are the maps' own, for any feature to use, not Trex's (Martin, 2026-12-07: "Keep maps in one spot"): `WorldPlaces` in `packages/traxmap` reads `assets/world/states.bin`, bundled beside the base map, and `WorldPlacesService` hands it to the app
  - the file holds 4,590 states and provinces in 253 countries from Natural Earth (public domain), the base map's own source, thinned to 1.4 MB. Its layout is described with `WorldPlaces`
  - its making belongs with the base map's, in mapmaker, and the app repo holds no tool for it (Martin, 2026-12-07: "Let MESHTRAX PI know it will talk with mapmaker. Keep the map making code in one place"). The one-off tool that made the first file went to MESHTRAX PI in a message that day; its text is also in commit 815568b8
  - as MESHTRAX PI reports (2026-12-07): mapmaker has the tool, the layout and the check values, and Martin answered there that the names stay English, the small pieces stay as Natural Earth has them, and the file stays bundled in the app beside `world.pmtiles`. All three are as built
  - mapmaker builds it now (`./tmm states`, as MESHTRAX PI reports, 2026-12-07). Its file and the bundled one are the same, byte for byte: sha256 `629af496…f03d9a12`, 1,436,543 bytes, checked here against the hash it sent. So the bundled file needs no change, and a later one comes from mapmaker
  - borders are right to about 700 m, so a state counts once about a kilometre of the line is in it
  - names are English. Some countries come in small pieces (the United Kingdom by district, Slovenia by municipality), so a Trex there can list several
  - not yet: the places in the search, in the sheet, or sent over the radio
- **Fixed after the first test in MeshTrax on phones (Martin, 2026-12-07):**
  - a zip in a Google Drive folder could not be picked. Android's picker goes by the type each storage app gives a file and greys out the rest, and Drive calls a zip made on Windows `application/x-zip-compressed` and a GPX file almost anything. So on Android any file can be picked (`trexImportTypes`), and the import names the ones it could not read, as it did. Elsewhere the dialog still shows GPX and zip files
  - the sender's card, once its packets have gone, is the one the others get: Open, Saved, and on the trip channel Follow. The line on air is thinned, so it isn't the sender's own line: a row of mine keeps the id of the Trex it was made from (`TrexShareStore.sentFrom`, a file beside the share), and Follow on it follows my own Trex. A row sent before this, or whose Trex was deleted since, offers Save of what was sent, as a receiver's does
- **Fixed after a review of what changed since 1.13.0 (2026-12-08; five things, none common):**
  - a split left both parts without heights, with contours installed, until the next change: `TrexStore.split` told its listeners inside its transaction, so the heights queue's next write went to a transaction that had closed. The store now tells its listeners only once a transaction is kept (`_transaction`), and when one fails it reads what it holds from the database again
  - two GPX files joined into one, or an end tag too many, ended the whole import with no message: the reader keeps what came before and marks the file damaged, and any error while reading one file lists it as not read and goes on to the next
  - a zip can make up the size it gives for a file. `package:archive` stops unpacking at that size, but has no limit for a size below zero, which is now refused (`_unpacked` in `zip.dart`)
  - Import, with the screen gone while the file picker was open (the radio drops, and the app goes back), threw and lost the import: the files picked are imported all the same, and the message shows on the screen that is up
  - a photo left out of reading a backup zip was dropped without a word, the zip being its only backup: the cap on one photo (20 MB) is gone, so a large picture picked on a computer comes back, and the photos left out (more than 200 MB in all, or not readable) are counted and said ("2 photos couldn't be read"); each stays a waypoint with its caption
  - a picture picked on a computer was kept as it is, at 5 to 10 MB and of any kind, where a phone's is a 1600 px JPEG: `image_picker` resizes only on phones, so 20 to 40 of them filled all that a backup zip's photos may come to. Every picked picture now goes through `trexPhotoJpeg` (`lib/services/trex_photo_jpeg.dart`): a JPEG within 1600 px is kept as it is, anything else is scaled down and written again, the right way up, by the `image` package (Flutter can't write a JPEG). Its place is read from the file as picked, as the kept picture is written without it. A file that is no picture says "The photo couldn't be kept"
  - not done: Export GPX with photos still holds every photo in memory at once
- **Not built yet for R1:**
  - "Open with MeshTrax", the share target and drag and drop: later, maybe (Martin, 2026-12-06). Off the mesh a Trex goes as Export GPX through the share sheet and comes in by Import, and picking the file by hand is fine for now
  - the small sheet that picks between lines under one tap (today the top line opens)
  - the Trex in the store's backup tests
  - straight stretches in Export GPX: it writes every Trex as a track, so they come back solid from the file
- **Text:** English only. The other 17 languages come in Trex's own translation pass after 1.13.0.
- **Renders:** `test/tools/trex_renders_test.dart` draws the screens at phone size, for review before an APK.

## The feature in one paragraph

A **Trex** is a line on the map to follow, with a name, a colour, heights worked out from MeshTrax's own contours packs, and its waypoints. Trex come from GPX files (one Trex per track), from your own TRAX track, from the Trex builder, from the route sheet's found route, or from another MeshTrax over the radio. They live in a **Trex** list of cards, sorted nearest first, and show on the map in a **Trex** layer. Tapping one opens its sheet, with the height profile, the numbers and the waypoints in order along the way. **Follow** makes it the **active Trex**: drawn bold in its colour, kept on the map, with how far you've come, how far is left, and a warning when you leave it. Any Trex can be edited, exported as GPX and sent over the radio, where it costs about as much airtime as a photo.

## Owner decisions

| Topic | Decision |
|---|---|
| Name | **Trex** (Martin, 2026-12-04). **Trax are the tracks behind people** (the breadcrumbs TRAX mode draws). **Trex are the routes they follow** (GPX and the rest). "Route", "routing" and "path" already mean mesh routing, Pathfinder and Route here. "Trail", "track" and "trip" belong to TRAX and the map. Trex is a name, like TRAX: never translated, "a Trex", "two Trex". |
| Import | One Trex per track (Martin, 2026-12-04). A file with several tracks gives several Trex. Grouping Trex for a trip may come later ([R7](#r7-groups-of-trex-for-a-trip)). |
| Size | Trex are simplified when imported: some files are huge (Martin, 2026-12-04). |
| Heights | From our own data, never from the file (Martin, 2026-12-04): the installed contours packs, through `packages/traxlos`. Ground below sea level goes flat (Martin, 2026-12-04). |
| Times | Not used for now (Martin, 2026-12-04): no drive time from a file's times. A Trex's numbers are its length, climb, descent, highest and lowest point, all from our data. |
| Save my TRAX track | Yes, and edit it (Martin, 2026-12-04). |
| Builder | Yes (Martin, 2026-12-04). |
| Active Trex | One at a time, from Follow. Drawn in its colour, stays on with the Trex layer off. Carried over from #242. |
| Not a third bottom tab | Trex opens from the Map screen. Carried over from #242. |
| Places | A Trex's card in the list says the states it passes through: "California • Nevada", and with their countries when it crosses a border: "California USA • Baja California MX" (Martin, 2026-12-07). The names come from a world set of states and provinces that comes with the app, not from the offline-map catalogue, and the far side of a border shows its state, not a town (Martin, 2026-12-07). |

Everything else in this plan is **proposed**: a current choice with a reason, open to change. The [open questions](#open-questions-for-martin) list the ones that need an answer before their step.

## What the test files show

Martin's test set (2026-12-04): 60 GPX files of 4x4 trails, which belong in `private/trex/` and are never committed. Twenty-four of them are from a commercial guidebook and carry its copyright. Measured with throwaway scripts, the radio sizes with traxshare's own `simplify` and `encodeTrail`:

- **Only tracks.** 60 files hold 95 tracks (`trk`) and no `rte` at all. One file holds 20 tracks, another 9. Each track has one `trkseg`.
- **Two kinds of file.**
  - 25 from a Garmin desktop app, with a height and a time on every point. Their colour says `Transparent`.
  - 35 drawn in a web drawing tool, with no heights, no times and mostly no waypoints.
- **Waypoints.** 174 in 29 files, 1 to 12 a file. 155 have code names (`V0701`) whose meaning is in the guidebook, with a copyright line as their description. Symbols: `Information` 155, then a few `Flag, Blue`, `Lodge`, `Mine`, `Campground`.
- **47 files start with a UTF-8 byte-order mark.**
- **Simplified** with Douglas–Peucker: 34,763 points in all, 16,969 at 5 m, 12,218 at 10 m, 8,274 at 20 m. The largest track (78 km, 2,031 points) keeps 1,007 at 5 m.
- **Over the radio**, at 10 m on an 8 m grid, with 132 bytes of points per packet: 49 of the 95 fit in 1 packet, 18 in 2, 11 in 3, 7 in 4, 3 in 5, 6 in 6, and the largest in 8. Median 129 bytes, 90th percentile 549, largest 975. About 14 bits a point. At 20 m the largest takes 5. These sizes leave out the name and the waypoints.

## Safety first

Trex are used where help is far away: remote desert, no cell service, often no repeaters. From the closed plan's safety review (SR-09), still right:
- **A Trex never looks more certain than it is.**
  - A break in a line stays a gap: nothing is drawn where nobody went.
  - Where no contours pack covers the ground, the profile shows a gap and the climb reads "at least".
  - Straight stretches (builder, editor, an `rte`) are drawn dashed and counted apart: "3.2 km off paths".
  - Every Trex says MeshTrax doesn't know closures, washouts or which tracks need 4x4.
- **A Trex from someone else shows where it came from:** the file's name and its copyright or author line, or the sender over the radio.
- **Nothing is relied on before its field test,** on real radios and both phone types.

## Words, names and where code goes

- **On screen:**
  - Trax are behind you, Trex are ahead of you. The help says it in those words, and the two never swap: a member's line from TRAX mode is never called a Trex, and a Trex is never called a track.
  - "Trex" names both the feature and each one: "a Trex", "Import Trex", "Active Trex", "Off Trex", "Trex layer".
  - It's written TREX, in capitals as TRAX is (Martin, 2026-12-05; before that "Trex", to look unlike TRAX). Every language keeps it as it is, as TRAX is kept.
  - "Waypoint" and "Follow" are plain words and are translated.
  - A route the route sheet finds (Route here) stays a route; Save makes it a Trex.
- **l10n prefix:** `trex_`. It isn't used today.
- **Package:** `packages/traxtrex` (Martin, 2026-12-04), named like the others: `trax` and one word, as `traxpix` is photos and `traxshare` is TRAX mode's reports. Its pubspec description: "Trex for MeshTrax: GPX in and out, simplified lines, distances along them, and the radio packets that carry them. Pure Dart, no screens." It holds:
  - GPX reading and writing
  - simplifying (traxshare's `simplify`) and the stored line format
  - distances along a line, matching a position to a Trex
  - the radio format of a Trex ([R5](#r5-sharing-a-trex-over-the-radio))
- **App:** `lib/services/trex_store.dart` (the tables), `lib/services/trex_heights.dart` (the heights queue), `lib/screens/trex_screen.dart` (the list), `lib/widgets/trex_card.dart`, `lib/widgets/trex_sheet.dart` (the thing sheet), `lib/screens/trex_editor_screen.dart` (R3 and R4).
- **Dependencies:** `xml` and `archive` are already in `pubspec.lock` as transitive dependencies. Listing them in `pubspec.yaml` doesn't change their versions, but it still goes in a PR of its own (CLAUDE.md).

## The data

Drift tables in `lib/storage/app_database.dart`, schema 12 to 13. Migrations create a table or add an index only if it's missing, so an interrupted first launch survives (`_createIndexIfMissing`).

**`TrexRows`**
- `id` (UUID text), `name`, `notes`, `colour`, `createdAt`, `updatedAt`
- `source`: `gpx`, `trax`, `built`, `found`, `radio`
- `sourceText`: the file name and its copyright, author and link lines, or the sender's name
- `line`: a blob, the segments one after another, each a point count then points as int32 latitude and longitude in 1e-7 degrees. 8 bytes a point: the 95 test Trex take about 136 KB in all.
- `straight`: which edges of the line run straight, off paths, as runs of edges (`TrexLine.encodeStraight`); null when none do
- `lengthM`, and `minLat`, `maxLat`, `minLon`, `maxLon` for the map and the nearest-first sort
- `heights`: a blob of int16 metres every 30 m along the line, −32768 where unknown
- `climbM`, `descentM`, `highestM`, `lowestM`, `heightsUnknownM` (metres of line with no contours)
- `heightsFrom`: the contours packs and their versions, so a newer pack starts a new sum

**`TrexWaypointRows`**
- `id`, `trexId`, `name`, `note`, `icon`, `lat`, `lon`
- `alongM` (metres from the start, where the waypoint's nearest point on the line is) and `offM` (how far from the line)

**Later:** `TrexPhotoRows` (R6), `TrexGroupRows` and `TrexGroupItemRows` (R7).

**Not stored:** the original GPX file, its heights and its times. Export writes the Trex as MeshTrax keeps it.

**Backups:** Trex are the user's own content, so they go in Android Auto Backup with the rest of the database. They are small. Their photos don't ([R6](#r6-photos-on-a-trex)).

## Order of work

| Step | What | Depends on |
|---|---|---|
| R1 | Library: import, heights, list, sheet, layer, active Trex, export | — |
| R2 | Following | R1 |
| R3 | Save my TRAX track; the editor | R1 |
| R4 | The builder; Save on the route sheet | R3 |
| R5 | Sharing over the radio; the trip's Trex | R1 (R2 for the trip's Trex) |
| R6 | Photos on a Trex | R1 |
| R7 | Groups of Trex for a trip (maybe) | R1 |

R5 can come before R3 and R4 if sharing matters more on the next trip ([open question 8](#open-questions-for-martin)). Each step is its own PR, with renders of each new screen shown to Martin before an APK is built.

## R1: the library

### Import

- **Where:** **Import** on the Trex screen opens the file picker (`file_selector`), several files at once, `.gpx` and `.zip`. On Android the picker offers every file, since it can only filter by the type a storage app reports (see Status). Later: "Open with MeshTrax" and the share target on Android, and drag and drop on desktop.
- **Reading** (`traxtrex`, in an isolate): our own reader on `package:xml`'s event parser, not `gpx` 2.3.0. That one throws away a whole file over one empty `<ele>` or `<time>` and builds every height and time we don't use. It reads:
  - `trk` with its `name`, `desc` and `cmt`; each `trkseg` and its `trkpt` latitude and longitude
  - `rte` with its `name` and `rtept`
  - `wpt` with `name`, `desc`, `cmt` and `sym`
  - `metadata`: `name`, `desc`, `author`, `copyright`, `link`
  - It skips the byte-order mark, every extension, and any point with a bad latitude or longitude. A file that isn't GPX is listed as "not a GPX file".
- **Zip files:** `package:archive`. Every `.gpx` inside, in folders too; everything else is skipped. Caps: 100 MB unpacked for the whole zip, 50 MB for one file and 200,000 points for one file. A zip's photos: 200 MB in all (`maxZipPhotoBytes`). A file whose size the zip gives as below zero is refused.
- **One Trex per `trk`.** Several `trkseg` in one `trk` become one Trex with gaps between them, never joined. The name is the track's, else the file's (with " 2", " 3" for further unnamed tracks in the file).
- **An `rte`** becomes a Trex of straight stretches between its points, which the editor can later make follow paths.
- **Waypoints** go with the Trex in the file whose line passes nearest. Each keeps its name, its note (`desc`, else `cmt`), and an icon from its `sym`, mapped onto `poi_kinds.dart` where one fits (`Campground`, `Mine`, `Lodge`) and a plain marker otherwise. One more than 500 m from the line shows its distance off it in the sheet.
- **A file with waypoints only** has no Trex in it, and the summary says so ([open question 2](#open-questions-for-martin)).
- **Simplify** each segment with traxshare's `simplify` at 5 m. Over 10,000 points after that, double the tolerance until it fits; no test file comes close.
- **Colour:** the next one from a fixed set of Trex colours. Each must stand out on the light, dark and topo maps, and none can be the blue of water, the red of SOS or your own track's colour. A file's colour is ignored.
- **Duplicates:** a Trex with the same name and the same line as one already kept is skipped, "already in Trex".
- **Progress and summary:** "Importing 12 of 60", then "60 files: 95 Trex. 1 file had none." Heights follow in the background.

### Heights from the contours packs

- **`ContourTerrain.heightsAlong`** (built 2026-12-04, `packages/traxlos/lib/src/line_heights.dart`) gives a profile along a line, beside `lineOfSight` and `groundAt`. It walks each segment pair by pair through the contour crossings as one path, with the same peaks from the map packs, and builds the same profile line of sight draws. The app gives it the packs in line of sight's order (`losPacksFrom`: 20 ft first wherever installed, whatever the units). It returns `LineHeights`:
  - a height every 30 m, NaN where no pack covers the ground
  - the climb and descent: each line crossed going up or down counts its interval, and the two ends their heights. GPS jitter can't add climb that isn't there, and every Trex is measured the same way.
  - the highest and lowest point, and the metres with no contours under them
- **Hills and valleys between two crossings of one line count nothing.** The profile still draws them, up to one interval high. Counting them made a rough straight line from Dantes View to Badwater climb 645 m from the 20 ft lines, because a path crosses the same line again and again on rough ground. Counting only lines crossed gives 518 m.
- **The finer lines count more climb on rough ground:** 518 m from the 20 ft lines against 210 m from the 10 m lines on that line, because they catch smaller gullies. Most Trex follow roads and trails, which cross fewer of them. Only someone with just the 10 m pack sees the lower number.
- **"At least":** where part of a Trex has no pack under it, its climb reads "at least". A hilltop between two crossings of the same line may stand up to one interval higher than counted, but that isn't flagged: nearly every Trex has one, and the words on all of them told nothing (the emulator walk, 2026-12-05).
- **Below sea level goes flat** (Martin, 2026-12-04): hardly anywhere has the problem. Where traxlos can't tell the height because the ground is inside the lowest contour line (`HeightIssue.belowLowestContour`; today's Death Valley packs have no lines below sea level, and the salt pan has no tile), the profile runs flat at that line's height. It's not a gap, and it doesn't make the climb "at least".
- **The queue** (`trex_heights.dart`) works out one Trex at a time in an isolate, because traxlos isn't safe from two isolates at once. The card says "Working out heights" until it's done. Installing, updating or deleting a contours pack starts it again for the Trex it touches (`heightsFrom`).
- **No pack:** the profile shows a grey gap, which `ElevationProfile` already draws for NaN, and the sheet offers "Download contours for <region>".
- **Every Trex gets its heights this way:** imported, TRAX, built, found and received over the radio.

### The Trex screen

- **Opened from** the Map screen's menu and the Chats menu, right under TRAX mode in both, the first screen's menu under Map, which is the way in with no radio connected (Martin, 2026-12-05), and the route sheet's Save ([open question 1](#open-questions-for-martin)).
- **Cards**, in the app's look:
  - a small picture of the line, drawn on its own (no map tiles, so it works with nothing downloaded), with its start and end marked
  - the name in bold
  - one grey line of facts: "46.7 km · ↑ 2,610 m · 12 km away", in the user's units through `GeoFormat`
  - the active Trex marked
  - its cover photo, from R6
- **Sort:** Near me (the default when the radio has a position), Name, Newest, Length. Near me measures to the nearest point of the line, not to its start, with the bounds as a first cut. A search field matches names.
- **Long-press a card:** the drag handle, a `SheetHeader`, then Follow, Rename, Colour and Export GPX. After a divider, Delete in red.
- **Select several:** Export (a zip of one GPX per Trex, see [Export GPX](#export-gpx)) and Delete. A big import that went wrong needs both.
- **Empty:** "No Trex yet", with Import.

### A Trex's sheet

`ThingSheet` (`lib/widgets/thing_sheet.dart`), like every thing in the app:
- **Top:** the Trex icon in its colour, the bold name, and the grey facts line.
- **Readouts:** the descent. The length and climb are in the facts line (with "3.2 km off paths" for straight stretches), and the highest and lowest on the profile.
- **The height profile:** `ElevationProfile`, with distances. Touching it marks that spot on the map.
- **Waypoints in order:** each with its icon, name and distance from the start ("V0705 · 12.4 km"), so a guidebook's numbered waypoints line up with its mileage. Tapping one shows it on the map.
- **Notes and source:** the notes, then the file's name and copyright line in grey.
- **The caveat:** one line saying MeshTrax doesn't know closures, washouts or which tracks need 4x4.
- **Buttons:** **Follow** (`FilledButton.tonal`), then Follow from the end, Share and Show on map (from the list) as `OutlinedButton.icon`. While following: Share, Turn around and Stop following. Edit, Rename, Colour, Export GPX and Delete are in its ⋮ menu.

### On the map

- **Tapping a Trex's line,** within about 16 dp of it, opens its sheet with the Trex in view above it. Where several lines are under the tap, a small sheet lists them first.
- **The Trex layer:** a tile in the layers sheet's Map details, right after Downloaded areas, with no heading of its own (Martin, 2026-12-05), on the Node Map and the no-radio map. Its picture is the app icon's background as it is: the seven circles and their dashed lines on black (`assets/map_layers/trex.webp`). It draws every Trex thin and muted in its colour, without waypoints. It turns on after the first import ([open question 4](#open-questions-for-martin)).
- **The active Trex:**
  - drawn wider in its colour with a light edge, so it reads on every map
  - arrows along it for its direction
  - a flag at the start and the finish
  - its waypoints with their icons, and their names from zoom 13
  - straight stretches dashed
  - it stays on with the Trex layer off
  - **Stop following** in its sheet clears it, with Undo; following another Trex replaces it
  - off the Trex, a dotted line from you to its nearest point
  - it's saved with the app's settings, so it's still there after a restart

### Export GPX

- **One Trex:** one GPX 1.1 file, written by `traxtrex` with `package:xml` in the schema's order, with the GPX 1.1 namespace (`writeGpx`). The closed plan found `gpx` 2.3.0's writer gets the namespace and the element order wrong.
- **Several Trex:** a zip with one such file per Trex (`writeGpxZip`), named after each Trex. GPX can't say which track a waypoint belongs to, so in one shared file each waypoint goes back to whichever line is nearest. Measured on the test set (2026-12-04): all 95 in one file, 15 of them lost or gained waypoints to lines on the same roads.
- **What it holds:**
  - `metadata`: the name and the time of export
  - one `trk` per Trex, with `name`, `desc` (the notes, then the source and copyright lines), and one `trkseg` per segment
  - `trkpt` with `ele` from our heights, left out where unknown
  - `wpt` with `name`, `desc` and `sym`
  - no extensions, so any app reads it
- **Round trip:** importing an exported file gives back the same Trex, with points within a few centimetres. A point within a hair of the 5 m tolerance can drop when it's simplified again (2 of 16,969 on the test set).
- **Out of the phone:** the share sheet or Save as, like the contacts export (`lib/utils/gpx_export.dart`).

**Done when:** the 60 test files import as 95 Trex. Heights are worked out wherever contours are installed, flat below sea level, and shown as gaps where no pack covers. The list sorts nearest first. The sheet, layer and active Trex draw as the renders Martin approved. An exported file passes a GPX 1.1 schema check and imports back the same.

## R2: following

- **Progress:** with an active Trex and a live position, a slim bar over the map says "12.4 km done · 30.3 km to go · Next: V0705 in 1.2 km".
  - The position is matched to the nearest point of the Trex within 100 m. It looks near the last match first, so a switchback or an out-and-back doesn't jump ahead.
  - The position comes from the radio: every 10 s while the map shows it (`self_motion.dart`). Following keeps the map's position reading going while the app is open ([open question 7](#open-questions-for-martin)).
- **On the profile:** the active Trex's sheet marks where you are.
- **Off Trex:** more than 100 m from the line for 30 s brings a vibration and a notification, "Off Trex: 240 m from Poker Flat", and "Back on Trex" when you return. There's a switch for it in the Trex's sheet ([open question 5](#open-questions-for-martin)).
- **Reversed:** **Follow reversed** in the sheet. Distances, the next waypoint and the profile run from the other end. It's a choice for this follow, not a copy of the Trex.
- **Map coverage:** opening or following a Trex checks a point every kilometre against the installed map and contours packs. "No map downloaded for 12 km of this Trex" comes with Download.
- **The map follows you** as it does today (the filled my-location button), with the Trex in view.

**Done when:** a drive along a test Trex (a recorded replay, then a field test) shows the right progress, warns when off it, and works reversed.

## R3: save my TRAX track; the editor

### Save my TRAX track

- **Your Trax becomes a Trex:** the line behind you, kept to follow again or share.
- **From** the TRAX sheet while TRAX mode is on: **Save my track as a Trex** (built 2026-12-04; the map has no sheet for your own dot). TRAX's question asks how much: since TRAX mode started, the last 2 hours, or all of it (`keepHours`). `TraxTrack.lines(since:)` gives the stretches, each piece whole.
- **Breaks stay gaps,** each piece a segment. Simplified at 5 m, with heights from contours, named with the date and time ("Track 4 Dec 14:02"). Rename it in the sheet.
- **Only your own track.** Other people's shared trails are not saved as Trex (the closed plan's decision 6b). Someone who wants their trail kept shares it as a Trex themselves (R5).
- **Later:** the recorder in [TRAX mode's not-built-yet list](trax-mode.md#not-built-yet) (start, stop, no cap) feeds the same Save.

### The editor

Its own screen, the full map with the Trex on it:
- **Points:** handles on a thinned set of the line's points (at 20 m, doubled until there are no more than 400), green at the start and red at the end. Tap one to pick it, then tap the map where it goes; tap the line to add one; Delete point removes it. Nothing on the map drags today, so moving is tap to pick and tap to place, as picking a location already is.
- **Trim:** Start here and End here on a picked point.
- **Split** at a picked point into two Trex, kept at once after a question (the part after it becomes "<name>, part 2"), and **Join** with another Trex end to end, from the menu (a straight stretch between, or a gap).
- **Waypoints:** long-press the line to add one; tap one to rename it, change its icon or note, move it or delete it.
- **Stretches:** each stretch between two handles is straight. With R4 it can follow paths.
- **Undo and redo.**
- **Saving** works out the heights again.

**Done when:** a saved TRAX track and an imported Trex can each be trimmed, split, joined and given waypoints, and undo brings back each change.

## R4: the builder

- **New Trex** on the Trex screen opens the editor empty: tap points on the map in order.
- **Each stretch** between two points either follows paths, with Valhalla through `RoutingService` and the Trex's path type (Paved, Dirt or Hiking) and the route sheet's options, or runs straight for a wash, dunes or open desert. Where there's no routing data, a stretch is straight and says so.
- **Helpers:** **Back to start** closes a loop. **Return the same way** adds the way back, every stretch since the Trex last left its start turned round. Once the Trex is back at its start, neither adds more until a stop leads away again. **Redo last stretch as …** shows when the path type chosen differs from the last stretch's: it finds that stretch again the new way, to the point that was tapped, as one undoable step; it doesn't show after Return the same way (the way back is no one stretch) or where it would change nothing. The type buttons themselves only choose how the next stretch goes, so a Trex can mix dirt roads and straight stretches.
- **While building:** the length, the climb (from contours) and "3.2 km off paths", updated as points change.
- **Save on the route sheet:** the found route from Route here becomes a Trex. Its start and destination become its points, and its line is kept as found.
- **Heights** come from contours here too, not from the routing tiles, so every Trex is measured the same way.

**Done when:** a Trex built across a mix of dirt roads and a straight desert stretch saves, reopens and edits like an imported one.

## R5: sharing a Trex over the radio

### On air

- **A new MeshTrax packet kind:** 5, a Trex packet, version 1, under data type `0x0170` (`packages/traxproto/proto/meshtrax.proto`, kinds 5 to 15 free).
- **The packets are traxdtp's** (`trexLayout`), the layout a photo goes in: a 6-byte header (the version and kind, the sender's key prefix, the retry count, a 1-byte id, the part's index and how many there are), then a body of at most 150 bytes; a repair packet, the XOR of the bodies, rebuilds any one lost part. At most 15 parts. docs/technical/photos.md describes the layout.
- **A Trex goes in parts**, one a packet, each body starting with its type:
  - **The line:** the first line part carries the name (UTF-8, at most 60 bytes; a longer one is shortened at a whole word and ends with "…", owner 2026-12-10: a 31-byte cut left "Point Lobos hike (OSM public tr"). Each segment starts with its first point, packed like a TRAX report's position, and its grid. Then the points with traxshare's `encodeTrail` (steps on the grid, zigzag, exp-Golomb order 3), in order. A part that doesn't start a segment carries on from the last point of the part before. So a segment has one grid, and where every point lands is known before the line is thinned.
  - **Waypoints:** each as an index into the sent line plus a small offset on an 8 m grid of their own, an icon byte and its name (at most 24 bytes, shortened the same way), after the line.
  - **Straight edges:** for a line with any, a part listing them as runs of edges (each its first edge, numbered by its point's place among the points sent, and how many), after the waypoints. The line is thinned run by run, so where it turns between paths and straight is sent as it is.
  - **The sender's name:** after the content of the first part that still has room for it, the protobuf message `TrexExtras` (`packages/traxproto/proto/meshtrax.proto`) carries the sender's radio name, at most 31 bytes, as much as the radio keeps of its name (`withSenderName`). It never adds a part, and with no room it isn't sent. A reader of 1.14 reads each part only as far as its content, so it skips these bytes; a reader skips the fields it doesn't know, so a later release can add fields there.
- **Fitting:** every point within 10 m of the line as it arrives: `simplify` measures against where the kept points land on the grid. A line that needs more than 8 parts at that goes at the finest tolerance that fits: it grows by 1.5 until the line fits, then the finest is found between the last two. The grid is 0.8 of the tolerance, 8 to 255 m. All 95 test Trex fit at 10 m, 49 of them in a single part. The distances are on a plane through each run's first point, so east to west the bound drifts with the latitude, about 1% for every 100 km a run goes north or south at 36 degrees: 10.3 m at the far end of a run 300 km to the south.
- **Later versions:** a part of a type a reader doesn't know is skipped.
- **Not sent:** heights (the receiver works them out from its own contours), notes, the source text and photos.
- **Missing parts:** asked for with a channel request (kind 4), as photos do, under the same rules (traxdtp's `DtpRules`, with the photo's times).

### In the chat

- **Send:** **Share** in the Trex's sheet picks a channel, shows the size ("5 packets, about like a photo"), and sends the parts as a photo's packets go (`sendChannelPackets`): one at a time, the radio quiet first, the same repeat checks and retries.
- **The sender's card:** the line, name and length, with the photo card's line under it ("Packet 2 of 5"). Once every packet has gone it is the receiver's card, for the sender's own Trex: **Open**, and on the trip channel **Follow**.
- **The receiver's card:** a ring of the parts as they arrive, then "Trex from <sender>: Poker Flat, 46.7 km", with **Open** (the map, with the Trex's sheet) and **Save** (to Trex).
- **The sender's name:** as a photo's (`SenderNames`): the name the Trex carried; else a chat node with the sender's key prefix, a saved contact, else one heard advertising; else the name an earlier photo or Trex from that prefix carried, kept until all discovered contacts are deleted; else "Node beef". Up to 1.14.2 the last of these was the bare prefix, "BEEF". A row filed under either takes the name once one is known, as a photo's does (`SenderNames.renameUnknown`, which the sweep Trex share with voice notes calls too, `DtpChat`'s, so on a phone without photos as well). A sender blocked as "Node beef", in any of the app's languages, or "BEEF", or under the name of the contact with their key, stays blocked whatever name their Trex carry, and the rows the block hides keep theirs.
- **Channels:** private channels, the trip channel and hashtag channels ([open question 6](#open-questions-for-martin)); never Public. On a hashtag channel the share dialog also says that anyone who knows its name can read the route, until the sender ticks "Don't show this again" (owner, 2026-12-10). Not in direct messages for now.
- **Older MeshTrax:** each part of the app checks its own kind (`MeshTraxKind.of`), so 1.13.0 should drop kind 5 quietly. Test it against 1.13.0 before R5 ships.

### The trip's Trex

- In TRAX mode, sharing a Trex on the trip channel can mark it **the trip's Trex**.
- Each member's MeshTrax shows a card: "Trip Trex from Martin: Poker Flat", with **Follow**.
- While members follow it, their dots say how far along it they are: "2.3 km behind you".

**Done when:** a Trex goes between two phones directly and through a repeater, a lost part is rebuilt from the repair packet or asked for again, and 1.13.0 ignores the packets.

## R6: photos on a Trex

- **Adding:** a photo from the phone, placed where it was taken (from its GPS data when it has some), where you are, or at a tapped point on the line. On Android, reading a photo's location needs `ACCESS_MEDIA_LOCATION`: `image_picker` copies the GPS tags when it resizes, but Android may remove them first (see Status).
- **Showing:** small thumbnails on the active Trex's line and a strip in its sheet. Any photo can be the card's cover.
- **Kept out of backups** (Martin, 2026-12-04). Android's Auto Backup gives an app 25 MB and backs up nothing for it once over, messages included. A Trex photo is 300–500 KB, so 50 would take it all.
  - Each photo goes in `files/trex_photos/` at 1600 px JPEG. Thumbnails are decoded small from it where they show.
  - Both are excluded from cloud backup in `data_extraction_rules.xml` and `backup_rules.xml`, as the map packs and photo model are; an Android 12+ device transfer takes them (batch D). On iPhone they're kept out of iCloud, as the photo model is.
  - What is backed up is the Trex and, for each photo, its place on the line and its caption: a few bytes. After a restore, each photo shows as "Photo not on this phone" until the backup zip is imported.
  - Export with photos is how photos are kept safe, and the originals stay in the phone's gallery: a photo taken in MeshTrax is saved there too.
- **Export:** GPX on its own as before, or a zip with the GPX and the photos, each photo a `wpt` with a `link` to its file. Importing that zip brings the photos back.
- **Not over the radio.** A photo over the mesh is its own message, which can already carry its position.

## R7: groups of Trex for a trip

Maybe (Martin, 2026-12-04):
- **A group** is a name and an ordered list of Trex: "Death Valley, March", day 1 to 4.
- **Picking a group** shows all its Trex on the map, and Follow goes from one to the next.
- **Export** writes a zip of one GPX per Trex, as for several Trex.
- **Filter chips** in the Trex list, one per group.

## Working rules

- **Git:** a worktree from `origin/master`. Stage named files only, commit locally, and push only when Martin says. "Ship it" is as in CLAUDE.md. Never commit `private/`.
- **APKs** for Martin's phone: `./buildapk.sh arm64` only. A worktree gets `giphy.key` and `android/key.properties` as links to `~/.config/meshtrax/`; never print or copy them.
- **No separate test app any more** (2026-12-07): Trex is in MeshTrax itself, and the `trexTest` build switch is gone. A build with Trex opens database v13, and a v12 build can't open that again, so a phone that has run it stays on builds with Trex.
- **Look before an APK:** render each new screen at phone size with real fonts and show Martin the pictures first. Widget tests use a block font and hide layout problems.
- **Text:**
  - plain words on screen, no other apps named
  - every new string in all 18 `lib/l10n/app_*.arb` files, with "TREX" left as it is in each
  - distances and heights through `GeoFormat` in the user's units, dates through `DateTimeHelper`, coordinates in the user's format
- **Code:** Material from `package:material_ui/material_ui.dart`. The look-and-feel rules in CLAUDE.md: thing sheets, drag handles, `SafeArea`, long-press menus.
- **Tests:**
  - small GPX files written in the test, never the private set
  - clocks injected
  - analyze as CI does: `flutter analyze --fatal-infos --fatal-warnings`
- **Radios:** heavy test sends on a test frequency, at most a couple of frames on the live mesh.

## Verification

- **GPX reading:**
  - a byte-order mark
  - an empty `<ele>` and `<time>`
  - no names, and several unnamed tracks in one file
  - several `trk` and several `trkseg`
  - an `rte`, and waypoints only
  - a file that isn't GPX, and one over the caps
  - a zip with folders, and a zip over its cap
- **Simplify and store:** the line read back equals the line simplified, within 1e-7 degrees. Gaps stay gaps.
- **Heights:**
  - traxlos's profile on small test contour tiles: climb counted per interval, "at least" at a hilltop, a gap with no pack, flat below sea level
  - by hand, on the private set: our profile against the guidebook files' own GPS heights, to see the error (never shown in the app)
- **Export:** schema order and namespace checked against GPX 1.1, and the round trip.
- **Following:** recorded drives replayed through the matcher, covering switchbacks, an out-and-back, a loop, reversed, and off the Trex and back.
- **Radio:**
  - parts encoded and decoded
  - one part lost and rebuilt from the repair packet
  - a missing part asked for
  - 1.13.0 ignoring kind 5
  - two phones directly, then through a repeater
- **Field:** follow a Trex on a desert drive, with the off-Trex warning, and share a Trex between two cars.

## Open questions for Martin

Recommendation first.

1. **Where Trex opens from:** the Map screen's menu and the layers sheet (recommended), or also a button on the map.
2. **A file with waypoints only:** skip it and say so (recommended), or add the waypoints as map pins.
3. **The original GPX file:** not kept, so export writes MeshTrax's version (recommended), or kept beside the Trex.
4. **The Trex layer:** on after the first import (recommended), or off until switched on.
5. **Off Trex:** 100 m for 30 s (recommended), or a setting.
6. **Sharing over the radio:** private channels and the trip channel (recommended), or public channels too.
7. **Position while following:** the radio's, every 10 s while the app shows the map (recommended for R2). Or keep reading it with the screen off, or use the phone's GPS as a local fallback (the closed plan's decision 21, never built).
8. **Order:** R1, R2, R3, R4, R5 (recommended), or radio sharing (R5) straight after R2.
9. **Trex photos and backups:** decided (Martin, 2026-12-04): kept out of backups, with Export with photos as their backup. See [R6](#r6-photos-on-a-trex).
10. **Drive time:** none for now (decided). Later, maybe an average speed you set per Trex.
