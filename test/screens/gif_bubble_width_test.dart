import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/screens/channel_chat_screen.dart';
import 'package:meshtrax/screens/chat_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/gif_message.dart';

// The owner, 2026-12-12: a GIF heard over eight repeaters sat at the left of
// a bubble as wide as its path line, with a wide gap on its right. The
// bubble is now the GIF's width, and the path wraps under it.
class _Radio extends MeshCoreConnector {
  _Radio({this.rows = const [], this.dms = const [], this.saved = const []});
  final List<ChannelMessage> rows;
  final List<Message> dms;
  final List<Contact> saved;

  @override
  bool get isConnected => true;
  @override
  List<Contact> get contacts => saved;
  @override
  Stream<List<ChannelMessage>> watchChannelMessages(
    Channel channel, {
    int limit = 200,
  }) => Stream.value(rows);
  @override
  Stream<List<Message>> watchConversation(
    Contact contact, {
    int limit = 200,
  }) async* {
    yield dms;
  }
}

final _channel = Channel(index: 1, name: '#trip', psk: Uint8List(16));
final _eightHops = Uint8List.fromList([
  0xF2, 0x1F, 0x8B, 0x18, 0x98, 0xED, 0xA9, 0x8B, //
  0x61, 0xB5, 0x41, 0xB1, 0xBE, 0xEF, 0xA2, 0x77,
]);
final _at = DateTime(2026, 12, 12, 18, 27);

/// The GIF [id] as a [width] × [height] picture, already downloaded.
Future<void> _gif(WidgetTester tester, String id, int width, int height) async {
  final image = await tester.runAsync(
    () => createTestImage(width: width, height: height),
  );
  PaintingBinding.instance.imageCache.putIfAbsent(
    NetworkImage('https://media.giphy.com/media/$id/giphy.gif'),
    () => OneFrameImageStreamCompleter(
      SynchronousFuture(ImageInfo(image: image!)),
    ),
  );
}

ChannelMessage _post(String id, String text) => ChannelMessage(
  senderName: 'SURF WB',
  text: text,
  timestamp: _at,
  isOutgoing: false,
  status: ChannelMessageStatus.sent,
  channelIndex: _channel.index,
  messageId: id,
  pathBytes: _eightHops,
  pathHashSize: 2,
);

Rect _bubbleOf(WidgetTester tester, Finder inside) => tester.getRect(
  find
      .ancestor(
        of: inside,
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).color != null,
        ),
      )
      .first,
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  Future<void> open(WidgetTester tester, _Radio radio, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final settings = AppSettingsService();
    await settings.setEnableMessageTracing(true);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: UiViewStateService()),
          ChangeNotifierProvider.value(value: ChatTextScaleService()),
          ChangeNotifierProvider.value(value: PathGraphService()),
          ChangeNotifierProvider.value(value: MessageRetryService()),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder gifOf(String id) =>
      find.byWidgetPredicate((w) => w is GifMessage && w.url.contains(id));

  void expectFitsGif(WidgetTester tester, Finder gif, {required double width}) {
    final picture = tester.getRect(gif);
    final bubble = _bubbleOf(tester, gif);
    expect(picture.width, closeTo(width, 0.01));
    expect(picture.left - bubble.left, 4);
    expect(bubble.right - picture.right, closeTo(4, 0.01));
  }

  testWidgets('a channel GIF with a long path: the bubble is the GIF\'s '
      'width, square or tall, and the path wraps under it; a text keeps its '
      'room', (tester) async {
    await _gif(tester, 'squareGif001', 480, 480);
    await _gif(tester, 'tallGif00001', 270, 480);
    await open(
      tester,
      _Radio(
        rows: [
          _post('a', 'g:squareGif001'),
          _post('b', 'g:tallGif00001'),
          _post('c', 'a plain line'),
        ],
      ),
      ChannelChatScreen(channel: _channel),
    );

    expect(find.byType(GifMessage), findsNWidgets(2));
    expectFitsGif(tester, gifOf('squareGif001'), width: 200);
    expectFitsGif(tester, gifOf('tallGif00001'), width: 200 * 270 / 480);

    final paths = find.textContaining('via F21F');
    expect(paths, findsNWidgets(3));
    for (final id in ['squareGif001', 'tallGif00001']) {
      final bubble = _bubbleOf(tester, gifOf(id));
      final path = tester.getRect(
        paths.evaluate().map((e) => find.byWidget(e.widget)).firstWhere(
          (p) => bubble.contains(tester.getCenter(p)),
        ),
      );
      expect(path.left - bubble.left, 12);
      expect(bubble.right - path.right, greaterThanOrEqualTo(12));
    }
    final text = _bubbleOf(tester, find.text('a plain line'));
    expect(text.width, greaterThan(208), reason: 'its path widens it');
  });

  testWidgets('a DM GIF, mine or theirs: the bubble is the GIF\'s width', (
    tester,
  ) async {
    await _gif(tester, 'squareGif001', 480, 480);
    await _gif(tester, 'tallGif00001', 270, 480);
    final ann = Contact(
      publicKey: Uint8List.fromList(List.generate(32, (i) => 0x30 + i)),
      name: 'Ann',
      type: advTypeChat,
      pathLength: 8,
      path: _eightHops,
      pathHashSize: 2,
      lastSeen: _at,
    );
    Message dm(String id, String text, {required bool mine}) => Message(
      senderKey: ann.publicKey,
      text: text,
      timestamp: _at,
      isOutgoing: mine,
      status: MessageStatus.delivered,
      messageId: id,
      pathLength: 8,
      pathBytes: _eightHops,
      pathHashSize: 2,
      pathFromPacket: true,
    );
    await open(
      tester,
      _Radio(
        saved: [ann],
        dms: [
          dm('d1', 'g:squareGif001', mine: false),
          dm('d2', 'g:tallGif00001', mine: true),
        ],
      ),
      ChatScreen(contact: ann),
    );

    expect(find.byType(GifMessage), findsNWidgets(2));
    expectFitsGif(tester, gifOf('squareGif001'), width: 200);
    expectFitsGif(tester, gifOf('tallGif00001'), width: 200 * 270 / 480);
    expect(find.textContaining('via F21F'), findsNWidgets(2));
  });
}
