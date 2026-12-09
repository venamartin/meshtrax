# MeshTrax

**MeshTrax** is a free, open-source client for **[MeshCore](https://meshcore.io/)** LoRa mesh-networking radios. Chat across long-range, off-grid mesh networks, without needing towers, internet, or accounts.

<a href="https://play.google.com/store/apps/details?id=com.vena.meshtrax"><img alt="Get it on Google Play" src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png" height="60"></a><a href="https://apps.apple.com/us/app/meshtrax/id6799214428"><img alt="Download on the App Store" src="docs/store/app-store-badge.png" height="60"></a><a href="https://apps.microsoft.com/detail/9N0DM90LRH49"><img alt="Get it from Microsoft" src="docs/store/ms-store-badge.svg" height="60"></a>


> **MeshTrax is UNOFFICIAL.**
> It is an independent, community-built app. It is **not** affiliated with, endorsed by, or supported by MeshCore or its creator. If you want the first-party experience, please use the **official MeshCore app** (see credits below).

---

## Credit

MeshTrax exists only because of the incredible work of the people who built the MeshCore ecosystem. Please support them:

- **[MeshCore](https://meshcore.io/)** — the open, lightweight LoRa mesh radio protocol, firmware, and official apps — is created and maintained by the MeshCore project and its community. It is the entire foundation this ecosystem, and this app, are built on. **If you want the official, best-supported experience, use the official MeshCore app, available from [meshcore.io](https://meshcore.io/).**

- **[MeshCore Open](https://github.com/zjs81/meshcore-open)** and its contributors — the open-source Flutter client that **MeshTrax is forked from.** MeshTrax builds directly on their excellent work.

MeshTrax is simply one more community client in the MeshCore world. All credit for the protocol, firmware, and official apps goes to the **MeshCore project and its creators**; all credit for the client foundation goes to **MeshCore Open** and its contributors.

Learn more about MeshCore:
- Official site: <https://meshcore.io/>
- Documentation: <https://docs.meshcore.io/>
- Protocol / firmware: <https://github.com/meshcore-dev/MeshCore>

---

## 📷 Screenshots

| Unified chats | Channel | Contacts | Node map |
|:---:|:---:|:---:|:---:|
| ![Unified chat inbox](docs/screenshots/chats-inbox.jpg) | ![Channel conversation](docs/screenshots/channel-conversation.jpg) | ![Contacts](docs/screenshots/contacts.jpg) | ![Node map](docs/screenshots/node-map.jpg) |

---

## Features

- **Unified chat inbox** — all your direct messages and channels together in one modern, messaging-app-style conversation list (think Signal/WhatsApp), rather than scattered across separate screens.
- **Direct & channel messaging** — 1:1 messages and encrypted channels secured with pre-shared keys.
- **Rich chat** — swipe-to-reply, emoji reactions, and inline GIFs.
- **Reliable delivery** — message delivery status and automatic retry over the mesh.
- **Background notifications** — get notified of new messages even when the app is closed, with a foreground service that keeps your radio connected.
- **Contacts** — add contacts by scanning or sharing QR codes, and organize them into groups.
- **Map** — see nodes, repeaters, and neighbors on an interactive map; check line of sight and radio reach offline, from the contours you downloaded; export tracks as GPX.
- **Offline maps** — download street maps, USGS topo maps, contours, hill shading, and NOAA charts by region, with parks drawn on the map and a built-in base map down to towns.
- **Trail routing** (Android and iOS) — plan routes offline on paved roads, dirt roads, and trails, with time, climb, and a height profile.
- **Points of interest** — search places, addresses, and coordinates offline, with Wikipedia text and photos.
- **Coordinates** — read and write positions in seven formats, including UTM, MGRS, and Maidenhead.
- **Telemetry** — view device and repeater sensor readings and battery levels.
- **Mesh routing tools** — message path tracing and automatic route rotation for better delivery.
- **Moderation** — block abusive senders and report objectionable content.
- **Auto-connect** — reconnect to your last device automatically on launch.
- **Themes & languages** — light/dark themes and many localizations.

### Connect your way
- **Bluetooth Low Energy (BLE)** — wireless pairing with your radio
- **USB serial** — wired connection, where supported
- **Local network / Wi-Fi (TCP)** — connect over your network by IP

---

## Requirements

MeshTrax is a **client** — it requires a compatible **MeshCore** device (a supported LoRa radio running MeshCore firmware) to do anything useful. It is not a standalone messenger. See <https://meshcore.io/> for supported hardware and firmware.

---

## 🚀 Getting started

- **Google Play:** [Get MeshTrax on Google Play](https://play.google.com/store/apps/details?id=com.vena.meshtrax)
- **App Store (iPhone/iPad):** [Download MeshTrax on the App Store](https://apps.apple.com/us/app/meshtrax/id6799214428)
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

[docs/](docs/README.md) has plain guides to Pathfinder and offline maps, a glossary of mesh terms, and the detailed technical material for contributors.

---

## Privacy & Terms

- [Privacy Policy](docs/privacy.md)
- [Terms of Use](docs/terms.md)

MeshTrax has no accounts and no analytics. Its only server is a download server for maps, routing data, and places, which receives none of your data. Your messages, contacts, and keys are stored only on your device and exchanged only with your own MeshCore hardware and the LoRa mesh. The app reaches the internet only for that map server, Giphy (GIFs) and YouTube (pictures for YouTube links), plus links you tap, and, if you turn on "Check sends with observers", the observer server you choose, which gets a fingerprint of each channel message you send, never its text. Line of sight, routing, and place search run on your device. See the Privacy Policy for the full details.

---

## License

MeshTrax is released under the **MIT License**. It is a fork of [MeshCore Open](https://github.com/zjs81/meshcore-open); see [LICENSE](LICENSE) for copyright details.

## Acknowledgments

- The **[MeshCore](https://meshcore.io/)** project and its creators — the protocol, firmware, and official apps that make all of this possible.
- **[MeshCore Open](https://github.com/zjs81/meshcore-open)** and its contributors — the upstream client MeshTrax is built from.
- Built with [Flutter](https://flutter.dev/).
- Offline maps from [OpenStreetMap](https://www.openstreetmap.org/) contributors, the [USGS National Map](https://www.usgs.gov/programs/national-geospatial-program/national-map), and [NOAA](https://nauticalcharts.noaa.gov/) charts; heights from [USGS 3DEP](https://www.usgs.gov/3d-elevation-program) and Copernicus GLO-30; the base map that comes with the app from [Natural Earth](https://www.naturalearthdata.com/) and [GeoNames](https://www.geonames.org/); places from OpenStreetMap and [Wikipedia](https://www.wikipedia.org/); routing by [Valhalla](https://github.com/valhalla/valhalla); line of sight from the contours (USGS 3DEP); GIFs from [Giphy](https://giphy.com/).
