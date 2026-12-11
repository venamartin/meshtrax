import 'package:material_ui/material_ui.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import 'radio_clock_help.dart';

/// Strip above a message list: sync progress, or the connection state
/// whenever the radio is not connected.
class ConnectionStatusBanner extends StatelessWidget {
  const ConnectionStatusBanner({
    super.key,
    required this.text,
    this.showSpinner = true,
    this.icon = Icons.bluetooth_disabled,
    this.onDismiss,
    this.onTap,
  });

  final String text;
  final bool showSpinner;
  final IconData icon;
  final VoidCallback? onDismiss;
  final VoidCallback? onTap;

  /// What a chat shows above its messages about the radio: not connected,
  /// another app on it, or its clock running ahead. Null when all is well.
  static Widget? forRadio(BuildContext context, MeshCoreConnector connector) =>
      ifDisconnected(context, connector) ??
      ifSecondApp(context, connector) ??
      ifClockAhead(context, connector);

  /// The warning for a radio whose clock runs ahead, which only the user
  /// can fix; a tap says how. Null when there is none.
  static Widget? ifClockAhead(
    BuildContext context,
    MeshCoreConnector connector,
  ) {
    final ahead = connector.deviceClockWarning;
    if (!connector.isConnected || ahead == null) return null;
    return ConnectionStatusBanner(
      text: context.l10n.radioClock_banner(describeClockAhead(context, ahead)),
      showSpinner: false,
      icon: Icons.schedule,
      onDismiss: connector.closeDeviceClockWarning,
      onTap: () =>
          showRadioClockHelp(context, ahead, connector.fixFastRadioClock),
    );
  }

  /// The warning for a radio another app is also driving, or null.
  static Widget? ifSecondApp(
    BuildContext context,
    MeshCoreConnector connector,
  ) {
    if (!connector.isConnected || !connector.secondAppSuspected) return null;
    return ConnectionStatusBanner(
      text: context.l10n.connection_secondApp,
      showSpinner: false,
      icon: Icons.devices_other,
      onDismiss: connector.dismissSecondAppWarning,
    );
  }

  /// The banner for a radio that is not connected, or null while it is.
  static Widget? ifDisconnected(
    BuildContext context,
    MeshCoreConnector connector,
  ) {
    if (connector.isConnected ||
        connector.state == MeshCoreConnectionState.disconnecting) {
      return null;
    }
    final l10n = context.l10n;
    if (!connector.willAutoReconnect) {
      return ConnectionStatusBanner(
        text: l10n.common_disconnected,
        showSpinner: false,
      );
    }
    return ConnectionStatusBanner(
      text: connector.state == MeshCoreConnectionState.connecting
          ? l10n.common_reconnecting
          : l10n.common_connectionLost,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: colors.primaryContainer,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: showSpinner
                      ? CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimaryContainer,
                        )
                      : Icon(icon, size: 16, color: colors.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (onDismiss != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    color: colors.onPrimaryContainer,
                    tooltip: context.l10n.common_close,
                    visualDensity: VisualDensity.compact,
                    onPressed: onDismiss,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
