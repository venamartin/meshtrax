import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/channel.dart';

/// What a channel shows as, the same everywhere: the Public channel, a
/// hashtag channel (its name starts with '#') or a private one.
enum ChannelKind {
  public(Icons.public),
  hashtag(Icons.tag),
  private(Icons.lock);

  const ChannelKind(this.icon);

  final IconData icon;

  static ChannelKind of(String name, String pskHex) =>
      pskHex.toLowerCase() == Channel.publicChannelPsk
      ? public
      : name.startsWith('#')
      ? hashtag
      : private;

  String label(AppLocalizations l10n) => switch (this) {
    public => l10n.channels_publicChannel,
    hashtag => l10n.channels_hashtagChannel,
    private => l10n.channels_privateChannel,
  };
}

extension ChannelKindOf on Channel {
  ChannelKind get kind => ChannelKind.of(name, pskHex);
}
