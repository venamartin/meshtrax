# MeshTrax - Flutter Client

Open-source Flutter client for MeshCore LoRa mesh networking devices.

## Build Commands

```bash
# Install dependencies
flutter pub get

# Run in debug mode
flutter run

# Build Android APK
flutter build apk

# Build iOS
flutter build ios

# Run static analysis
flutter analyze

# Run tests
flutter test
```

## Project Structure

```
lib/
├── main.dart                    # App entry point, MaterialApp setup with Provider
├── connector/
│   └── meshcore_connector.dart  # BLE communication layer (MeshCoreConnector)
├── screens/
│   ├── scanner_screen.dart      # BLE device scanning (home screen)
│   ├── device_screen.dart       # Connected device hub with navigation
│   ├── chat_screen.dart         # Chat interface (placeholder)
│   ├── contacts_screen.dart     # Contacts list (placeholder)
│   └── settings_screen.dart     # Device info and app settings
└── widgets/
    └── device_tile.dart         # Device list item with signal strength
```

## Architecture

### State Management
- **Provider** with `ChangeNotifier` pattern
- `MeshCoreConnector` is the central state holder for BLE connection
- Screens use `Consumer<MeshCoreConnector>` for reactive UI updates

### Theming
- Material 3 design (`useMaterial3: true`)
- System-based dark/light mode (`ThemeMode.system`)
- Blue color scheme seed

### Material from `material_ui`
- Since Flutter 3.50 the Material widgets come from the `material_ui` package; the copy inside Flutter is deprecated and fails CI's analyze step
- `LegacyMaterialBridge` (`lib/widgets/legacy_material_bridge.dart`, used in `main.dart`) gives packages still on Flutter's own copy (today: emoji_picker_flutter) the app's theme and translations; take it out when they have moved. A test of such a package's widget needs it in its `MaterialApp.builder` too
- `appLocalizationsDelegates` (`lib/l10n/l10n.dart`) stands in for the generated `AppLocalizations.localizationsDelegates`, which still lists the old delegates (flutter/flutter#191072); a test with a non-English locale must use it

## BLE Protocol

### Nordic UART Service (NUS)
- **Service UUID**: `6e400001-b5a3-f393-e0a9-e50e24dcca9e`
- **RX Characteristic**: `6e400002-b5a3-f393-e0a9-e50e24dcca9e` (Write to device)
- **TX Characteristic**: `6e400003-b5a3-f393-e0a9-e50e24dcca9e` (Notify from device)

### Device Discovery
- Scans for devices with known name prefixes
- Filters by `platformName` or `advertisementData.advName`

### Connection States
```dart
enum MeshCoreConnectionState {
  disconnected,
  scanning,
  connecting,
  connected,
  disconnecting,
}
```

### Frame I/O
- **Send**: `MeshCoreConnector.sendFrame(Uint8List data)`
- **Receive**: `MeshCoreConnector.receivedFrames` stream of `Uint8List`

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| flutter_blue_plus | ^2.3.15 | BLE communication |
| provider | ^6.1.5+1 | State management |
| material_ui | >=1.11.0 <1.12.0 | Material widgets (one minor version at a time) |

`pubspec.lock` is committed, so every machine and CI build with the same versions. Change versions in a PR of their own (`flutter pub upgrade`, or a new constraint).

## Platform Configuration

### Android (`android/app/src/main/AndroidManifest.xml`)
- `BLUETOOTH`, `BLUETOOTH_ADMIN` (API 30 and below)
- `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`, `BLUETOOTH_ADVERTISE` (API 31+)
- `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` (for BLE scanning)

### iOS (`ios/Runner/Info.plist`)
- `NSBluetoothAlwaysUsageDescription`
- `NSBluetoothPeripheralUsageDescription`

## Coding Conventions

### Code Philosophy
- **Minimal**: Only write code that is necessary. Avoid over-engineering.
- **Organized**: Keep related code together. One responsibility per file.
- **Maintainable**: Favor readability over cleverness. Simple is better.

### Style
- Use `StatelessWidget` with `Consumer` for state-dependent UI
- Use `const` constructors where possible
- Prefix private methods/fields with `_`
- Center app bar titles (`centerTitle: true`)
- **Material widgets only** - no Cupertino or custom widgets
- Import them from `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`
- Handle disconnection gracefully: stay on the screen; chats, maps and contacts stay readable with no radio, and the connect bar (`ConnectBar`) connects one

### Look and feel
The whole app has one look and feel:
- Tapping a thing (a node, a pin, a person, a place) opens a bottom sheet, never a centred popup. On the map, the thing stays in view above it.
- A thing's sheet is `ThingSheet` (`lib/widgets/thing_sheet.dart`): icon, bold name, one grey line of facts, flat readouts (`Readout`), then buttons.
- Actions are buttons. The main one is shaded (`FilledButton.tonal`) in a sheet and full colour (`FilledButton`) in a centred popup. The rest are `OutlinedButton.icon`.
- Centred popups are only for a question, a warning or a short form: a Cancel text button and a full-colour answer.
- Every sheet has the drag handle and closes by a drag, a tap outside or Back. No Cancel or Close rows.
- Every sheet clears Android's navigation bar (`SafeArea`, or `MediaQuery.paddingOf(context).bottom`).
- Help and reading popups close with an X at the top.
- Long-press menus: the drag handle, a `SheetHeader`, icon-and-label rows, the risky ones (Clear, Delete) after a divider in orange and red, no Cancel row.
- Readouts are not buttons: flat, no outline or shadow.

### Avoid
- Premature abstractions - don't create helpers until needed in 3+ places
- Unnecessary comments - code should be self-explanatory
- Feature flags or backwards-compatibility shims
- Over-engineered error handling for impossible scenarios

## Key Files

| File | Purpose |
|------|---------|
| `lib/connector/meshcore_connector.dart` | All BLE logic - scanning, connecting, data transfer |
| `lib/screens/scanner_screen.dart` | Entry point UI, device list |
| `lib/main.dart` | App configuration, theme, Provider setup |
| `pubspec.yaml` | Dependencies and project metadata |

## Placeholder Screens

The following screens are implemented as placeholders and need full implementation:
- `chat_screen.dart` - Mesh chat functionality
- `contacts_screen.dart` - Contact management
- `settings_screen.dart` - Radio settings, node identity, location (partially implemented)
