import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/helpers/structured_message.dart';
import 'package:meshtrax/l10n/app_localizations_en.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/widgets/channel_kind.dart';
import 'package:meshtrax/widgets/structured_message_card.dart';

void main() {
  const secret = '0123456789abcdef0123456789abcdef';
  final offroad = Channel.formatPskHex(
    Channel.derivePskFromHashtag('#offroad'),
  );

  test('Public, hashtag or private, with its icon and name', () {
    final l10n = AppLocalizationsEn();
    for (final (name, key, kind, icon, label) in [
      (
        'Public',
        Channel.publicChannelPsk,
        ChannelKind.public,
        Icons.public,
        'Public channel',
      ),
      (
        'Public',
        Channel.publicChannelPsk.toUpperCase(),
        ChannelKind.public,
        Icons.public,
        'Public channel',
      ),
      ('#offroad', offroad, ChannelKind.hashtag, Icons.tag, 'Hashtag channel'),
      ('Family', secret, ChannelKind.private, Icons.lock, 'Private channel'),
    ]) {
      final found = Channel.fromHex(1, name, key).kind;
      expect(found, kind, reason: name);
      expect(found.icon, icon, reason: name);
      expect(found.label(l10n), label, reason: name);
    }
  });

  test('a shared channel\'s card has the same icon', () {
    ShareMessage share(String name, String key) => ShareMessage(
      kind: ShareKind.channel,
      name: name,
      keyHex: key,
      url: 'meshcore://channel/add',
    );
    expect(StructuredMessageCard.iconFor(share('Family', secret)), Icons.lock);
    expect(
      StructuredMessageCard.iconFor(share('#offroad', offroad)),
      Icons.tag,
    );
    expect(
      StructuredMessageCard.iconFor(share('Public', Channel.publicChannelPsk)),
      Icons.public,
    );
  });
}
