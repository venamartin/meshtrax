import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/utils/app_logger.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../widgets/request_status_line.dart';
import '../services/repeater_command_service.dart';
import '../widgets/routing_dialog.dart';
import '../widgets/snr_indicator.dart';
import '../helpers/snack_bar_builder.dart';

/// The key prefix each entry of a neighbours reply carries.
const int _neighborsKeyLen = 4;

/// The entries of a neighbours reply: [resultsCount] of them, or those
/// read whole when it is cut short.
@visibleForTesting
List<Map<String, dynamic>> parseNeighborsData(
  BufferReader buffer,
  int resultsCount,
) {
  final neighbors = <Map<String, dynamic>>[];
  try {
    for (var i = 0; i < resultsCount; i++) {
      final publicKey = buffer.readBytes(_neighborsKeyLen);
      final lastHeard = buffer.readUInt32LE();
      final snr = buffer.readInt8() / 4.0;
      neighbors.add({
        'contact': null,
        'publicKey': publicKey,
        'lastHeard': lastHeard,
        'snr': snr,
      });
    }
  } catch (e) {
    // A reply shorter than its count: the entries read whole are kept.
    appLogger.error(
      'Error parsing neighbors data: $e',
      tag: 'NeighborsScreen',
    );
  }
  return neighbors;
}

class NeighborsScreen extends StatefulWidget {
  final Contact repeater;
  final String password;

  const NeighborsScreen({
    super.key,
    required this.repeater,
    required this.password,
  });

  @override
  State<NeighborsScreen> createState() => _NeighborsScreenState();
}

class _NeighborsScreenState extends State<NeighborsScreen> {
  int _neighborCount = 0;

  bool _isLoading = false;
  RequestProgress? _status;
  bool _isLoaded = false;
  bool _hasData = false;
  RepeaterCommandService? _commandService;
  List<Map<String, dynamic>>? _parsedNeighbors;

  int _resolveRepeaterIndex = -1;

  Contact _resolveRepeater(MeshCoreConnector connector) {
    if (_resolveRepeaterIndex >= 0 &&
        _resolveRepeaterIndex < connector.contacts.length &&
        connector.contacts[_resolveRepeaterIndex].publicKeyHex ==
            widget.repeater.publicKeyHex) {
      return connector.contacts[_resolveRepeaterIndex];
    }
    _resolveRepeaterIndex = connector.contacts.indexWhere(
      (c) => c.publicKeyHex == widget.repeater.publicKeyHex,
    );
    if (_resolveRepeaterIndex == -1) {
      return widget.repeater;
    }
    return connector.contacts[_resolveRepeaterIndex];
  }

  @override
  void initState() {
    super.initState();
    final connector = Provider.of<MeshCoreConnector>(context, listen: false);
    _commandService = RepeaterCommandService(connector);
    _loadNeighbors();
    _hasData = false;
  }

  String fmtDuration(double seconds) {
    if (seconds < 60) {
      return '${seconds.toStringAsFixed(1)}s';
    }

    final int m = (seconds ~/ 60).toInt();
    final double s = seconds - (60 * m);

    if (m < 60) {
      return '${m}m ${s.toStringAsFixed(0)}s';
    }

    final int h = m ~/ 60;
    final int m2 = m % 60;

    return '${h}h ${m2}m';
  }


  void _handleNeighborsResponse(MeshCoreConnector connector, Uint8List frame) {
    final buffer = BufferReader(frame);
    final contacts = connector.allContactsUnfiltered;
    try {
      final neighborCount = buffer.readUInt16LE();
      final parsedNeighbors = parseNeighborsData(buffer, buffer.readUInt16LE());
      contacts.where((c) => c.type == advTypeRepeater).forEach((repeater) {
        for (var neighborData in parsedNeighbors) {
          final publicKey = neighborData['publicKey'];
          if (listEquals(
            repeater.publicKey.sublist(0, _neighborsKeyLen),
            publicKey,
          )) {
            neighborData['contact'] = repeater;
          }
        }
      });

      setState(() {
        _parsedNeighbors = parsedNeighbors;
        _neighborCount = neighborCount;
      });

      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.neighbors_receivedData),
        backgroundColor: Colors.green,
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isLoaded = true;
        _hasData = true;
      });
    } catch (e) {
      appLogger.error('Error handling neighbors response: $e');
      // Not left spinning, with its refresh off.
      if (!mounted) return;
      setState(() => _isLoading = false);
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.neighbors_errorLoading(e.toString())),
        backgroundColor: Colors.red,
      );
    }
  }

  Future<void> _loadNeighbors() async {
    final service = _commandService;
    if (service == null) return;

    setState(() {
      _isLoading = true;
      _isLoaded = false;
      _status = null;
    });
    try {
      final connector = Provider.of<MeshCoreConnector>(context, listen: false);
      final repeater = _resolveRepeater(connector);
      // Retries, per-attempt escalation, timeout-model training and path
      // stats all live in the service — this used to be one frame and one
      // timer, which turned every ~5%-loss packet into a red banner.
      //[version][number of requested neighbors][offset_16bit][order by][len of public key]
      final payload = await service.sendBinaryRequest(
        repeater,
        Uint8List.fromList([
          reqTypeGetNeighbors,
          0x00,
          0x0F,
          0x00,
          0x00,
          0x00,
          _neighborsKeyLen,
        ]),
        onAttempt: (attempt, attempts, route, wait) {
          if (!mounted) return;
          setState(() =>
              _status = RequestProgress.asking(attempt, attempts, route, wait));
        },
      );
      if (!mounted) return;
      _status = null;
      _handleNeighborsResponse(connector, payload);
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoaded = false;
          _status = const RequestProgress.noAnswer(
              RepeaterCommandService.maxBinaryRequestAttempts);
        });
        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.neighbors_requestTimedOut),
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoaded = false;
          _status = null;
        });

        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.neighbors_errorLoading(e.toString())),
          backgroundColor: Colors.red,
        );
      }
    }
  }

  @override
  void dispose() {
    _commandService?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final repeater = _resolveRepeater(connector);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.neighbors_repeatersNeighbors,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              repeater.name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: RoutingIcon(contact: repeater),
            tooltip: l10n.routing_title,
            onPressed: () =>
                RoutingDialog.show(context, contact: repeater),
          ),
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadNeighbors,
            tooltip: l10n.repeater_refresh,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _loadNeighbors,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_status != null) RequestStatusLine(_status!, widget.repeater),
              if (_status == null &&
                  !_isLoaded &&
                  !_hasData &&
                  (_parsedNeighbors == null || _parsedNeighbors!.isEmpty))
                Center(
                  child: Text(
                    l10n.neighbors_noData,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              if (_isLoaded ||
                  _hasData &&
                      !(_parsedNeighbors == null || _parsedNeighbors!.isEmpty))
                _buildNeighborsInfoCard(
                  "${l10n.repeater_neighbors} - $_neighborCount",
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNeighborsInfoCard(String title) {
    final connector = Provider.of<MeshCoreConnector>(context, listen: false);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).textTheme.headlineSmall?.color,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            for (final entry in _parsedNeighbors!.asMap().entries)
              _buildInfoRow(
                entry.value['contact'] != null
                    ? entry.value['contact'].name
                    : context.l10n.neighbors_unknownContact(
                        "<${pubKeyToHex(entry.value['publicKey'])}>",
                      ),
                context.l10n.neighbors_heardAgo(
                  fmtDuration(entry.value['lastHeard'] + 0.0),
                ),
                entry.value['snr'],
                connector.currentSf!,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    double snr,
    int spreadingFactor,
  ) {
    final snrUi = snrUiFromSNR(snr, spreadingFactor);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(value),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(snrUi.icon, color: snrUi.color, size: 18.0),
                  Text(
                    snrUi.text,
                    style: TextStyle(fontSize: 10, color: snrUi.color),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
