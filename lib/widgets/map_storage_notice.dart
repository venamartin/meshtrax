import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../services/map_storage.dart';

/// The SD card holding the maps, when it matters: out since the start,
/// taken out while the app runs, or back again. Nothing otherwise, and
/// nothing where maps aren't kept on a card.
class MapStorageNotice extends StatelessWidget {
  /// A card over the map rather than a line in a list.
  final bool floating;

  const MapStorageNotice({super.key, this.floating = false});

  @override
  Widget build(BuildContext context) {
    final storage = MapStorage.instance;
    if (storage == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final l10n = context.l10n;
        final out = storage.missing || storage.cardOut;
        final text = storage.missing
            ? l10n.offlineMaps_cardOut
            : storage.cardOut
            ? l10n.offlineMaps_cardTakenOut
            : storage.cardBack
            ? l10n.offlineMaps_cardBack
            : null;
        if (text == null) return const SizedBox.shrink();
        final tile = ListTile(
          leading: Icon(
            out ? Icons.sd_card_alert : Icons.sd_card,
            color: out ? Theme.of(context).colorScheme.error : null,
          ),
          title: Text(text),
        );
        return floating ? Card(child: tile) : tile;
      },
    );
  }
}
