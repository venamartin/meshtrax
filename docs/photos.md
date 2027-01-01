# Photos

Send a photo to a channel over the mesh, with no phone network or internet. Unfamiliar words are explained in the [glossary](glossary.md).

## How it works

A photo is far too big for a LoRa radio. MeshTrax shrinks it on your phone with an AI model, to a code of about 400 bytes: 2 to 6 radio packets, and one more with the repair packet.

The phones that receive it rebuild a picture from that code with the same model. The picture keeps the scene: its layout and colours, vehicles, people. Its fine detail is made up by the model, though, so signs and text don't come through. Every rebuilt picture says "AI reconstructed", small in a corner, and has the MeshTrax footprint, faint, in the other. It isn't a record of what was there, so put what matters in a tag or a message.

## Before you start

- Android (64-bit), an iPhone or a Mac. Your radio needs companion firmware 1.15 or later.
- The photo model, about 1.2 GB: turn on **Photos** in App settings, Messaging, and download it there. Keep MeshTrax open until it finishes; progress also shows in Offline maps, and it follows **Download on Wi‑Fi only**.
- Rebuilding a photo needs about 1.4 GB of free memory. If there isn't enough, MeshTrax frees the map's memory and checks again, and tells you if there still isn't room. On a phone with 4 GB of memory, a photo may only rebuild before you open the map, or after restarting MeshTrax.

## Sending a photo

1. In a channel's chat, tap **+**, then **Photo**.
2. Take a photo or choose one, then move and zoom until what matters fills the square. Close up, it comes through much clearer: something small in a wide shot can come back as shapes the AI made up. **Blur faces** is on: your phone blurs any faces it finds before the photo is coded, because the AI can't rebuild faces and would make them up. If the blurred photo doesn't pass the safety check, the faces are covered in grey instead.
3. To send only what matters, tap **Subject only** under the photo, then tap it: your dog, a vehicle, a person. Tap more things to add them, or **Clear** to start again. Everything else turns black, which costs almost nothing, so the photo takes fewer packets; zoom out and it takes fewer still, though a small subject comes through with less detail. **Auto crop** puts the square around what you tapped, so the most important part of a tall or wide photo fills it.
4. Tap **Preview**. The photo is checked and coded, then rebuilt exactly as the others will see it. Tap the picture to see it full screen: zoom in, or tap **Enhance 4×** as the others can.
5. Type a tag if it helps, up to 24 characters, such as "Spring flowing". It travels as text, exactly as you type it, so the rebuild can't change it.
6. To show where you are, turn on **Include location** and pick how exact: about 10 km, 600 m, 40 m or 2 m. It's your radio's location now, from its GPS or the one you set. The finer it is, the more of a packet it takes, and it's off again for the next photo.
7. Tap **Send**. The photo goes into the chat straight away and you're back in the chat. Its packets go from there, one at a time, and a line under the photo says how it's going: "Packet 2 of 4", "Packet 2 of 4 again", "Packet 2 of 4: asking observers". MeshTrax pauses after each packet, so an SOS or a message sent meanwhile goes first. If your radio stops taking the packets, the photo turns red and the line says why.

A photo goes the way the channel's messages go: through the repeaters, within the channel's region if it has one. **Zero hop** sends it only to the radios in direct range; repeaters don't pass it on. On a Nearby only channel every photo goes zero hop. **Repair packet** sends one more packet, so the photo still arrives if any one packet is lost. It's on until you turn it off, and stays the way you left it for your next photo. It counts as a packet for the [wait between photos](#on-meshcore-frequencies). A photo the safety check flags can't be sent.

Through repeaters, your radio listens for each packet being passed on:
- Each packet follows a message's rules before the next one goes. It waits up to 30 seconds to be passed on, and if no repeater was heard passing it on, it goes again, as many times as **Max Channel Message Retries** allows, and not at all at 0. Two or more repeaters passing it on is enough. A repeater you marked in Pathfinder as moving with you doesn't count.
- With **Check sends with observers** on, a packet an observer heard doesn't go again. A packet only one repeater passed on waits for the observers, while they have heard your radio lately, and if none of them heard it, it goes once more, as a message does. Once one packet has gone again with no observer hearing it, the rest of that photo doesn't wait for them.
- In a region where observers don't hear you, turn **Check with observers in** that region off in the channel's **Region** popup. MeshTrax also learns it by itself: after 3 messages or photos there that no observer heard, it stops asking for 48 hours, then tries again.
- A packet sent again goes out as a new packet, so repeaters pass it on again, as they do a message sent again.
- A photo with lost packets can take a few minutes this way. Receiving phones wait up to 20 minutes for its packets.
- Your photo then shows the checks a message does: one grey check while your radio listens, two green checks once repeaters passed on every packet the others need, and the amber check when some weren't heard. Hold the amber check to see how many were. With **Check sends with observers** on, the ear appears when an observer heard any of its packets, as on a message, and **Packet Path** lists the observers.
- Zero hop, no repeater passes it on, so it keeps its one check.

## On MeshCore frequencies

On the frequencies of MeshCore's standard presets, photos share the air with everyone, so MeshTrax holds them back:
- Before each photo it asks you to confirm, with how much airtime the photo takes, measured in text messages (a photo is usually as much as 8), and whether repeaters pass it on.
- On Public and hashtag channels it first explains that most people there won't see the photo, since only MeshTrax shows photos, and what's better: zero hop, a private channel, a tighter crop, one photo rather than a series. **Don't show this again** skips that explanation, not the question.
- Through repeaters, the next photo waits after your last one, by the size of that last one, the repair packet included:
  - 1 packet: no wait;
  - 2 packets: 5 minutes;
  - 3 packets: 10 minutes;
  - 4 or more packets: 20 minutes.

  MeshTrax tells you as soon as you tap **Photo**, before you pick one, and offers zero hop: it reaches only the radios near you, and never waits. A photo no repeater was heard carrying doesn't count, as long as your radio heard a repeater in the last minute (then none carried it) and, with **Check sends with observers** on, no observer heard it.
- At least four packets' airtime between packets, so a photo takes no more than about a quarter of the air around you. Through repeaters, MeshTrax waits longer, until each packet has cleared the repeaters near you.

The Off-Grid presets, TRAX included, and custom frequencies have none of these limits.

## Receiving a photo

- A photo shows in the chat under the sender's name, with its tag and location, if any, under it. A photo carries the sender's radio name, so it shows under their name even if you never heard their advert. When the picture leaves no room for it, it shows under the name an earlier photo or TREX of theirs carried. **Map** and **Navigate** work as on a shared location. Tap it to see it full screen: it's rebuilt there first, in about 20 seconds on an older phone and a few seconds on a recent one. Pinch or double-tap to zoom. A Subject only photo shows its subject framed, in the chat and full screen.
- If photos are off on your phone, or the photo model isn't on it yet, a photo you receive shows **Turn on photos**. It turns photos on and, once you say yes to its size, downloads the model; the photo shows how far it got, and once it's in, tap the photo to see it.
- Don't want photos at all? With photos off, that photo also shows **No photos**. After a tap, chats show nothing when someone sends a photo: no photo coming in above the message box, and no photo line. Photo lines already in your chats that have no picture are hidden too. To undo it, turn off **Hide photos from others** in App settings, Messaging, or turn on **Photos**.
- **Enhance 4×**, at the bottom, enlarges it to 2048 × 2048. An AI model on your phone sharpens it, so fine detail may be made up. It takes about 4 seconds on an older phone, 1 on a recent one, and needs about 1 GB of free memory. MeshTrax keeps only the rebuilt photo, not the enhanced one.
- **Save**, at the top, saves what's on screen to your photos (on a Mac, where you choose), with "AI reconstructed" and the footprint in its corners. The ⋮ menu has **About this photo** and, for a photo you received, **Report** and **Block**.
- To skip the taps, turn on **Rebuild received photos automatically** in App settings, Messaging, Photos: each photo then rebuilds as it arrives, while MeshTrax is open and the phone has the memory. On phones with 8 GB of memory or more, **Enlarge photos automatically** enlarges a photo as it opens full screen.
- MeshTrax 1.12.0 can't exchange photos with 1.12.1 or later. Update the phone that is still on 1.12.0.
- While a photo comes in, a line above the message box says how far it got, for example "📷 Photo 3a from Bob: 4 of 10 packets so far".
- While packets are still missing, a greyed button counts down to when you can ask for them, for example "Ask in 2:41": if nothing more comes by then, they count as lost. Each packet that arrives starts the countdown again.
- When packets were lost on the way (a later one came, or nothing came for 3 minutes), the line says how many and offers **Ask for the rest**. Your phone first waits a few seconds ("Asking…"), in case someone else who lost the same packets asks first. If they did, your phone doesn't ask too: it says "Someone asked; waiting", and their answer brings the packets to you as well. If that answer doesn't come, Ask for the rest is back after a couple of minutes. Otherwise it asks, and the sender's phone sends just those packets again, once each. A phone nearby that got the whole photo may send them first if its owner turned on **Help others get the rest** (see below). You can ask again after a couple of minutes, until a day after the photo's first packet. Photos from MeshTrax 1.12.0 can't be asked for.
- A photo that didn't arrive whole says so, 20 minutes after its first packet, for example "📷 Photo 3a incomplete: 3 of 5 packets". For a day after its first packet that line still offers **Ask for the rest**: your phone keeps what came, also while MeshTrax is closed, and the sender's phone keeps the photo as long. When the rest arrives, the line becomes the photo. A sender on MeshTrax 1.13.0 or older keeps a photo for only 20 minutes, so an ask after that gets no answer.
- Don't want a photo, a TREX or a voice note that's coming in? Tap the **X** beside Ask for the rest, on the strip above the message box or on its "incomplete" line. It goes, with what came of it, and your phone ignores the rest of it if that still arrives.

**Help others get the rest** (App settings → Messaging, off until you turn it on): when someone on a channel asks for pieces of a photo, voice note or TREX that reached your phone whole, your phone can send those pieces for them. The phone closest to them goes first and the others hear it and stay quiet, so usually only one phone sends, and the whole area sends at most 15 such pieces in 10 minutes. The first time your phone could have helped, MeshTrax asks you once whether to turn it on.

## Safety

- Every photo is checked by an image safety classifier on your phone before it's sent, and every rebuilt or enlarged picture before it's shown. A flagged picture shows only "Image hidden".
- **Report** hides a photo for good and sends a report to the MeshTrax developer from inside the app, now or when you next have internet. Add what's wrong if you like. The photo goes with it only if you tick **Include the photo**, and then only as its code. **Block** drops that sender's photos.
- Nothing about your photos goes to a server. The [privacy policy](privacy.md) says what is kept on your phone.

## Licences

The model that rebuilds photos is built on Stability AI's SD-Turbo, with the AEIC image codec and AdcSR's decoder, and the safety check uses an image classifier built on SwiftFormer. Faces are found with MediaPipe's BlazeFace, and what you tap for Subject only and Auto crop is outlined with MediaPipe's Interactive Segmenter. Powered by Stability AI. App settings, Photos, **Licences** shows the notice and licences that come with them.
