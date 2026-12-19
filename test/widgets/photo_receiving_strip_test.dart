import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/services/photo_mesh.dart';
import 'package:meshtrax/services/photo_reassembler.dart';
import 'package:meshtrax/widgets/dtp_ask.dart';
import 'package:meshtrax/widgets/photo_receiving_strip.dart';

// Martin, 2026-11-27: the asks for a photo's lost packets are grouped, so
// the line says when the ask waits its turn and when someone else asked.
void main() {
  PhotoReceiving line({
    bool canAsk = false,
    DateTime? askableAt,
    bool asking = false,
    bool othersAsked = false,
    int asked = 0,
    DateTime? incompleteSince,
  }) => (
    key: const ImageStreamKey(
      senderPrefix: 0xBEEF,
      imgId: 0x3a,
      channelIndex: 1,
    ),
    senderName: 'Bob',
    received: 2,
    total: 4,
    lost: 2,
    canAsk: canAsk,
    askableAt: askableAt,
    asking: asking,
    othersAsked: othersAsked,
    asked: asked,
    incompleteSince: incompleteSince,
  );

  Future<void> show(WidgetTester tester, PhotoReceiving r) async {
    PhotoMesh.receiving.value = [r];
    addTearDown(() => PhotoMesh.receiving.value = const []);
    // The owner's phone.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: PhotoReceivingStrip(
            channel: Channel(index: 1, name: 'Trip', psk: Uint8List(16)),
          ),
        ),
      ),
    );
    expect(find.text('Bob'), findsOneWidget);
    // A no-break space keeps "2 lost" on one line.
    expect(
      find.text('3a · 2 of 4 packets · 2\u00A0lost'),
      findsOneWidget,
    );
  }

  testWidgets('lost packets offer Ask for the rest', (tester) async {
    await show(tester, line(canAsk: true));
    expect(find.text('Ask for the rest'), findsOneWidget);
  });

  // Owner, 2026-12-15: "Some people don't want to get the photo and just
  // want to cancel it."
  testWidgets('one coming in has the X that cancels it, from its first '
      'packet, with nothing to ask for yet', (tester) async {
    await show(tester, line());
    expect(find.byTooltip('Cancel'), findsOneWidget);
  });

  // Martin, 2026-12-07: "When waiting for a photo or a Trex to arrive (the
  // person receiving) it is hard to know when you have the option to
  // request lost packets."
  group('before the rest can be asked for', () {
    final now = DateTime(2026, 12, 7, 17);
    var clock = now;
    setUp(() {
      clock = now;
      DtpAsk.clock = () => clock;
    });
    tearDown(() => DtpAsk.clock = DateTime.now);

    testWidgets('a greyed button counts down to it, then turns on', (
      tester,
    ) async {
      await show(
        tester,
        line(askableAt: now.add(const Duration(minutes: 2, seconds: 10))),
      );
      expect(find.text('Ask in 2:10'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );

      clock = now.add(const Duration(seconds: 70));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Ask in 1:00'), findsOneWidget);

      clock = now.add(const Duration(minutes: 2, seconds: 10));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Ask in 0:00'), findsNothing);
      expect(find.text('Ask for the rest'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
    });

    testWidgets('after an ask, the line says what became of it, not a '
        'countdown', (tester) async {
      await show(
        tester,
        line(asked: 2, askableAt: now.add(const Duration(minutes: 1))),
      );
      expect(find.text('Asked for 2 packets'), findsOneWidget);
      expect(find.textContaining('Ask in'), findsNothing);
    });

    testWidgets('nothing missing to ask for, nothing shows', (tester) async {
      await show(tester, line());
      expect(find.byType(FilledButton), findsNothing);
    });
  });

  testWidgets('while the ask waits its turn, the line says Asking…', (
    tester,
  ) async {
    await show(tester, line(asking: true));
    expect(find.text('Asking…'), findsOneWidget);
    expect(find.text('Ask for the rest'), findsNothing);
  });

  testWidgets('when someone else asked, the line says so', (tester) async {
    await show(tester, line(othersAsked: true));
    expect(find.text('Someone asked; waiting'), findsOneWidget);
    expect(find.text('Ask for the rest'), findsNothing);
  });

  testWidgets('after this phone asked, the line says for how many', (
    tester,
  ) async {
    await show(tester, line(asked: 2));
    expect(find.text('Asked for 2 packets'), findsOneWidget);
  });

  // Owner, 2026-12-05: a photo seen later could no longer be asked for. Once
  // the chat says a photo is incomplete it is no longer coming in, and its
  // own line asks.
  group('a photo the chat said is incomplete', () {
    final since = DateTime(2026, 12, 5, 17, 56);

    ChannelMessage message(String packetHash) => ChannelMessage(
      senderName: 'Bob',
      text: '📷 Photo 3a incomplete: 2 of 4 packets',
      timestamp: since,
      isOutgoing: false,
      status: ChannelMessageStatus.sent,
      channelIndex: 1,
      packetHash: packetHash,
    );

    Future<void> showBoth(WidgetTester tester, ChannelMessage message) async {
      PhotoMesh.receiving.value = [
        line(canAsk: true, incompleteSince: since),
      ];
      addTearDown(() => PhotoMesh.receiving.value = const []);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: Column(
              children: [
                PhotoIncompleteCard(message: message),
                PhotoReceivingStrip(
                  channel: Channel(index: 1, name: 'Trip', psk: Uint8List(16)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    testWidgets('is asked for from its own line, not from the strip', (
      tester,
    ) async {
      await showBoth(
        tester,
        message('photo-incomplete:beef:58:${since.millisecondsSinceEpoch}'),
      );
      expect(find.text('Bob'), findsNothing, reason: 'not in the strip');
      expect(
        find.descendant(
          of: find.byType(PhotoIncompleteCard),
          matching: find.text('Ask for the rest'),
        ),
        findsOneWidget,
      );
      // A card: what it is, then its id and packets, not the line as text.
      expect(find.text('Photo incomplete'), findsOneWidget);
      expect(find.textContaining('of 4 packets'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(PhotoIncompleteCard),
          matching: find.byTooltip('Cancel'),
        ),
        findsOneWidget,
        reason: 'the X beside Ask for the rest',
      );
    });

    testWidgets('an older line of that sender and number offers nothing', (
      tester,
    ) async {
      await showBoth(tester, message('photo-incomplete:beef:58:1'));
      expect(find.text('Ask for the rest'), findsNothing);
      expect(find.byTooltip('Cancel'), findsNothing);
      // The line as it was written, without its camera.
      expect(find.textContaining('📷'), findsNothing);
    });
  });
}
