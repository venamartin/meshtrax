import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../screens/chats_screen.dart';
import '../screens/scanner_screen.dart';

/// Above the bottom bar while no radio is connected: one tap to connect the
/// last companion again, and the scanner for any other radio. Hidden while
/// a radio is connected.
class ConnectBar extends StatelessWidget {
  const ConnectBar({super.key});

  static const _scannerRoute = 'scanner';

  static void openScanner(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute(
      settings: const RouteSettings(name: _scannerRoute),
      builder: (_) => const ScannerScreen(),
    ),
  );

  /// Once a radio connects from a screen the scanner opened: back to the
  /// chats the scanner was opened from, else the chats in the scanner's place.
  static void showChats(BuildContext context) {
    final navigator = Navigator.of(context);
    var fromChats = false;
    navigator.popUntil((route) {
      if (fromChats) return true;
      fromChats = route.settings.name == _scannerRoute;
      return !fromChats && route.isFirst;
    });
    if (!fromChats) {
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => const ChatsScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final connector = context.watch<MeshCoreConnector>();
    final state = connector.state;
    if (connector.isConnected ||
        state == MeshCoreConnectionState.disconnecting) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final name = connector.lastDeviceName;
    final connecting = state == MeshCoreConnectionState.connecting ||
        state == MeshCoreConnectionState.scanning;
    return Material(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        child: Row(
          children: [
            if (connecting) ...[
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name == null
                      ? l10n.connectBar_connecting
                      : l10n.connectBar_connectingTo(name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ] else if (connector.hasLastDevice && name != null) ...[
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.bluetooth_searching),
                    label: Text(
                      l10n.connectBar_connect(name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onPressed: connector.connectLastDevice,
                  ),
                ),
              ),
            ] else
              Expanded(
                child: Text(
                  l10n.connectBar_notConnected,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            IconButton(
              icon: const Icon(Icons.more_horiz),
              tooltip: l10n.connectBar_otherRadio,
              onPressed: () => openScanner(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// In place of a chat's message box while no radio is connected.
class ConnectToSendBar extends StatelessWidget {
  const ConnectToSendBar({super.key});

  @override
  Widget build(BuildContext context) {
    final connector = context.read<MeshCoreConnector>();
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Expanded(child: Text(l10n.connectBar_connectToSend)),
            FilledButton.tonal(
              onPressed: () => connector.hasLastDevice
                  ? connector.connectLastDevice()
                  : ConnectBar.openScanner(context),
              child: Text(l10n.connectBar_connectShort),
            ),
          ],
        ),
      ),
    );
  }
}
