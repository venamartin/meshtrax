# MeshTrax

**MeshTrax** is a free, open-source client for **[MeshCore](https://meshcore.io/)** LoRa mesh-networking radios. Chat across long-range, off-grid mesh networks, without needing towers, internet, or accounts.

<a href="https://play.google.com/store/apps/details?id=com.vena.meshtrax"><img alt="Get it on Google Play" src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png" height="60"></a><a href="https://apps.apple.com/us/app/meshtrax/id6799214428"><img alt="Download on the App Store" src="docs/store/app-store-badge.png" height="60"></a><a href="https://apps.microsoft.com/detail/9N0DM90LRH49"><img alt="Get it from Microsoft" src="docs/store/ms-store-badge.svg" height="60"></a>


> **MeshTrax is UNOFFICIAL.**
> It is an independent, community-built app. It is **not** affiliated with, endorsed by, or supported by MeshCore or its creator. If you want the first-party experience, please use the **official MeshCore app** (see credits below).

---

## Credit

MeshTrax exists only because of the work of the people who built the MeshCore ecosystem. Please support them:

- **[MeshCore](https://meshcore.io/)**: the open, lightweight LoRa mesh radio protocol, firmware and official apps, created and maintained by the MeshCore project and its community. It is the foundation this app is built on. **For the official, best-supported experience, use the official MeshCore app from [meshcore.io](https://meshcore.io/).**
- **[MeshCore Open](https://github.com/zjs81/meshcore-open)** and its contributors: the open-source Flutter client that **MeshTrax is forked from**.

MeshTrax is one more community client in the MeshCore world. Learn more about MeshCore at its [official site](https://meshcore.io/), in its [documentation](https://docs.meshcore.io/), and in the [protocol and firmware repository](https://github.com/meshcore-dev/MeshCore).

---

## 📷 Screenshots

| Unified chats | Channel | Contacts | Node map |
|:---:|:---:|:---:|:---:|
| ![Unified chat inbox](docs/screenshots/chats-inbox.jpg) | ![Channel conversation](docs/screenshots/channel-conversation.jpg) | ![Contacts](docs/screenshots/contacts.jpg) | ![Node map](docs/screenshots/node-map.jpg) |

---

## Features

### Messaging
- **One chat list**: direct messages, channels and rooms together, with unread counts, filters, pins and mute.
- **Direct and channel messages**: private messages to one contact, and channels locked with a shared key.
- **Rich chat**: replies, mentions, reactions, GIFs, drawings and formatted text.
- **Cards**: locations, events, notices, weather alerts and contacts show as cards. An SOS repeats until you cancel it and always alerts.
- **Photos and voice notes** (experimental; Android, iPhone and Mac): send a photo or a short voice message on a channel in a few radio packets. The phones that receive it rebuild it with an AI model.
- **Rooms**: read and post on room servers, with replies, mentions and announcements.
- **Delivery you can see**: delivery status and automatic retries. Pathfinder learns your mesh and picks the route for each direct message.
- **Notifications**: new messages reach you while the app is in the background, and your radio stays connected.
- **Moderation**: block senders and report content.

### Trips
- **TRAX mode** (experimental): one tap takes your group's radios off the regular mesh for a trip, and one tap brings them back. Everyone's location shows on the map with the trail behind it.
- **TREX** (experimental): routes to follow. Import or export GPX, build a route on the map, and share it over the radio.

### Maps
- **Node map**: contacts, repeaters and pins on the map, with line of sight, radio reach and path traces.
- **Offline maps**: download street maps, USGS topo maps, contours, hill shading and NOAA charts by region. Parks are drawn on the map, and a base map down to towns comes with the app.
- **Trail routing** (Android and iPhone): plan routes offline on paved roads, dirt roads and trails, with time, climb and a height profile.
- **Routes on the water**: with NOAA charts downloaded, plan a boat trip offline.
- **Search**: places, addresses and coordinates offline, with Wikipedia text and photos. Read and write positions in seven formats, including UTM, MGRS and Maidenhead.

### Radios
- **Contacts**: add them by QR code, link or key, give them nicknames and notes, and sort them into groups.
- **Repeaters and telemetry**: status, settings and sensor readings for the repeaters you manage, and battery levels for your own radio.
- **Regions**: keep a channel's messages to the repeaters that serve one area.
- **Radio settings**: presets, backup and restore, and auto-connect to your last radio.
- **Themes and languages**: light and dark themes, in 18 languages.

### Connect your way
- **Bluetooth Low Energy (BLE)**: wireless pairing with your radio
- **USB serial**: wired connection, where supported
- **Local network / Wi-Fi (TCP)**: connect over your network by IP

---

## Requirements

MeshTrax is a **client** — it requires a compatible **MeshCore** device (a supported LoRa radio running MeshCore firmware) to do anything useful. It is not a standalone messenger. See <https://meshcore.io/> for supported hardware and firmware.

---

## 🚀 Getting started

- **Google Play:** [Get MeshTrax on Google Play](https://play.google.com/store/apps/details?id=com.vena.meshtrax)
- **App Store (iPhone, iPad and Mac):** [Download MeshTrax on the App Store](https://apps.apple.com/us/app/meshtrax/id6799214428)
- **Microsoft Store (Windows):** [Get MeshTrax from the Microsoft Store](https://apps.microsoft.com/detail/9N0DM90LRH49)
- **Linux (desktop PC & Raspberry Pi):** one-line installer, see below.
- **Build from source:** see below.

### Linux (desktop PC & Raspberry Pi)

Install — or upgrade — with one command:

```bash
curl -fsSL https://raw.githubusercontent.com/venamartin/meshtrax/master/install.sh | bash
```

This installs MeshTrax under `~/.local/share/meshtrax`, adds it to your applications menu, and puts a `meshtrax` command on your `PATH`. No root required. Re-run the same command any time to upgrade — it checks the latest release and does nothing if you are already up to date.

Requires a **64-bit** OS: `uname -m` should print `aarch64` (Raspberry Pi and other 64-bit ARM) or `x86_64` (a 64-bit Intel or AMD PC). The installer picks the matching build. Every release from v1.11.0 has both; earlier ones have the Raspberry Pi build only. The Raspberry Pi build needs 64-bit Raspberry Pi OS Bookworm or newer. 32-bit Raspberry Pi OS is not supported — reflash with the 64-bit image. For USB-serial radios, add yourself to the `dialout` group:

```bash
sudo usermod -aG dialout $USER   # then log out and back in
```

Without the installer, download `meshtrax-linux-x64-v….zip` (PC) or `meshtrax-linux-arm64-v….zip` (Raspberry Pi) from the [releases page](https://github.com/venamartin/meshtrax/releases), unzip it, and run `./meshtrax` in the folder.

No internet? Put [`install.sh`](https://raw.githubusercontent.com/venamartin/meshtrax/master/install.sh) in one folder with the zip for your machine and its `.sha1` file, for example on a USB drive, and run `bash install.sh` there. It installs that zip, checked against the `.sha1`, without going online. If the folder holds several versions, it takes the newest, and it never replaces a newer MeshTrax unless you ask with `--version`. Releases carry `install.sh` beside their zips, so a folder of a release's files is ready as it is.

To pin a specific version, or to remove MeshTrax:

```bash
curl -fsSL https://raw.githubusercontent.com/venamartin/meshtrax/master/install.sh | bash -s -- --version v1.7.22
curl -fsSL https://raw.githubusercontent.com/venamartin/meshtrax/master/install.sh | bash -s -- --uninstall
```

#### Ubuntu and other desktop Linux on a 64-bit PC

MeshTrax runs on Ubuntu 22.04 or newer, Debian 12, Linux Mint 21 or newer, and Fedora 36 or newer. A normal desktop install already has what the app needs. The installer itself needs `unzip`, and `curl` to download, which Ubuntu doesn't always include:

```bash
sudo apt install curl unzip
```

After installing, open MeshTrax from the applications menu. The `meshtrax` command works from your next login, when Ubuntu adds `~/.local/bin` to your `PATH`.

On a minimal Ubuntu or Debian install without a full desktop, add the libraries the app loads:

```bash
sudo apt install libgtk-3-0 libegl1 libgles2 xdg-user-dirs
```

### Build from source

MeshTrax is a [Flutter](https://flutter.dev/) app.

```bash
# Install dependencies
flutter pub get

# Run on a connected device
flutter run

# Build an Android APK
flutter build apk

# Run on Windows
flutter run -d windows

# Run on Linux
flutter run -d linux

# Build the Linux release zip in Docker (x64 on an x86-64 host, arm64 on arm64)
tool/linux_docker/build.sh
```

---

## Reporting bugs and suggesting features

- **Found a bug?** [Open a bug report](https://github.com/venamartin/meshtrax/issues/new?template=bug_report.yml). In the app: Settings → Report a bug, under About.
- **Have an idea?** [Suggest a feature](https://github.com/venamartin/meshtrax/issues/new?template=feature_request.yml).
- **Want to send a fix?** Read [CONTRIBUTING.md](CONTRIBUTING.md) first, and open an issue to talk it over before you start a pull request.

---

## Documentation

[docs/](docs/README.md) has plain guides to Pathfinder, offline maps and photos, what's new in each release, a glossary of mesh terms, and the detailed technical material for contributors.

---

## Privacy & Terms

- [Privacy Policy](docs/privacy.md)
- [Terms of Use](docs/terms.md)

MeshTrax has no accounts, no analytics and no ads. Your messages, contacts and keys are stored only on your device and exchanged only with your own MeshCore radio and, through it, the mesh. The app goes online only for:

- **The MeshTrax download server**: maps, routing data, places, and the photo and voice models. It receives none of your data.
- **Giphy and YouTube**: GIFs, and the pictures of YouTube links. Both can be turned off.
- **The report inbox**: only when you report a photo.
- **An observer server you choose**: only if you turn on "Check sends with observers". It gets a fingerprint of each channel message you send, never its text.
- **Links you tap.**

Line of sight, routing and place search run on your device. On Android, the QR scanner's Google library may send Google its own usage statistics. The [Privacy Policy](docs/privacy.md) has the full details.

---

## License

MeshTrax is released under the **MIT License**. [LICENSE](LICENSE) has the copyright details, including MeshCore Open's.

## Data and software

- Built with [Flutter](https://flutter.dev/).
- Offline maps from [OpenStreetMap](https://www.openstreetmap.org/) contributors, the [USGS National Map](https://www.usgs.gov/programs/national-geospatial-program/national-map) and [NOAA](https://nauticalcharts.noaa.gov/) charts.
- Heights from [USGS 3DEP](https://www.usgs.gov/3d-elevation-program) and Copernicus GLO-30. Line of sight comes from the contours.
- The base map that comes with the app from [Natural Earth](https://www.naturalearthdata.com/) and [GeoNames](https://www.geonames.org/).
- Places from OpenStreetMap and [Wikipedia](https://www.wikipedia.org/).
- Routing by [Valhalla](https://github.com/valhalla/valhalla).
- GIFs from [Giphy](https://giphy.com/).
