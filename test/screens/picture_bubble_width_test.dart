import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxpix/traxpix.dart' show PhotoPosition;

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/youtube_link.dart';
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
import 'package:meshtrax/services/heard_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/photo_store.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/gif_message.dart';
import 'package:meshtrax/widgets/photo_message_card.dart';
import 'package:meshtrax/widgets/youtube_thumbnail.dart';

// The owner, 2026-12-12: a GIF heard over eight repeaters sat at the left of
// a bubble as wide as its path line, with a wide gap on its right; a Short
// and a photo did too. A picture's bubble is now the picture's width, and
// the path, a caption and a photo's Map and Navigate wrap under it. No
// picture changes size.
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

// A private channel, posts from a saved contact: their pictures load at
// once.
final _channel = Channel(
  index: 1,
  name: 'Trip',
  psk: Uint8List.fromList(List.generate(16, (i) => 0x10 + i)),
);
final _eightHops = Uint8List.fromList([
  0xF2, 0x1F, 0x8B, 0x18, 0x98, 0xED, 0xA9, 0x8B, //
  0x61, 0xB5, 0x41, 0xB1, 0xBE, 0xEF, 0xA2, 0x77,
]);
// Under a day old: the chat shows its time alone, with no date to widen it.
final _at = DateTime.now().subtract(const Duration(minutes: 1));
const _photo = '1796351621886_302737454_photof8';
const _short = 'https://youtube.com/shorts/AbCdEfGhIjK';
const _smallShort = 'https://youtube.com/shorts/ZyXwVuTsRqP';
const _video = 'https://youtu.be/QwErTyUiOp1';

/// A picture at [url], [width] × [height], as if downloaded: tests have no
/// internet.
Future<void> _cache(
  WidgetTester tester,
  String url,
  int width,
  int height,
) async {
  final image = await tester.runAsync(
    () => createTestImage(width: width, height: height),
  );
  PaintingBinding.instance.imageCache.putIfAbsent(
    NetworkImage(url),
    () => OneFrameImageStreamCompleter(
      SynchronousFuture(ImageInfo(image: image!)),
    ),
  );
}

Future<void> _gif(WidgetTester tester, String id, int width, int height) =>
    _cache(
      tester,
      'https://media.giphy.com/media/$id/giphy.gif',
      width,
      height,
    );

/// A Short's thumbnail and first frame (9:16), and a video's picture. The
/// Short has no uploaded cover: tests have none to give.
Future<void> _youTube(WidgetTester tester) async {
  final short = YouTubeLink.find(_short)!;
  await _cache(tester, short.pictureUrls[1], 1280, 720);
  await _cache(tester, short.shapeUrl, 270, 480);
  await _cache(tester, YouTubeLink.find(_video)!.pictureUrls.first, 1280, 720);
}

final _surf = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x60 + i)),
  name: 'SURF WB',
  type: advTypeChat,
  pathLength: 8,
  path: _eightHops,
  pathHashSize: 2,
  lastSeen: _at,
);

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

/// A YouTube picture: its box under the play mark.
Finder _youTubePicture(String url) => find.descendant(
  of: find.byWidgetPredicate((w) => w is YouTubeThumbnail && w.link.url == url),
  matching: find.byType(AspectRatio),
);

void main() {
  late Directory tmp;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tmp = Directory.systemTemp.createTempSync('picture-bubble');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tmp.path,
        );
    PackageInfo.setMockInitialValues(
      appName: 'MeshTrax',
      packageName: 'test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    final photos = Directory('${tmp.path}/photos')..createSync();
    File('${photos.path}/$_photo.aeic').writeAsBytesSync([1, 2, 3]);
    final record = PhotoRecord(
      messageId: _photo,
      bytes: 3,
      packets: 4,
      outgoing: false,
      tag: 'Ridge top',
      position: PhotoPosition.at(36.4501, -116.85, bytes: 5),
    )..flagged = false;
    File('${photos.path}/$_photo.json')
        .writeAsStringSync(jsonEncode(record.toJson()));
    await PhotoStore.instance.load();
  });

  tearDownAll(() => tmp.deleteSync(recursive: true));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  tearDown(() => PaintingBinding.instance.imageCache.clear());

  /// [textScale]: the test font draws every letter a square, so a Short's
  /// link, and the picture as wide as it, are narrow only in smaller type.
  Future<void> open(
    WidgetTester tester,
    _Radio radio,
    Widget screen, {
    double textScale = 1,
  }) async {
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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
    // A Short's cover, asked for first, fails with no internet.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
  }

  Finder gifOf(String id) =>
      find.byWidgetPredicate((w) => w is GifMessage && w.url.contains(id));

  /// [picture] fills its bubble but for the thin edge; [width] if given.
  void expectFits(WidgetTester tester, Finder picture, {double? width}) {
    final box = tester.getRect(picture);
    final bubble = _bubbleOf(tester, picture);
    if (width != null) expect(box.width, closeTo(width, 0.01));
    expect(box.left - bubble.left, 4);
    expect(bubble.right - box.right, closeTo(4, 0.01));
  }

  /// The path line inside the bubble around [picture]: it wraps there.
  void expectPathWraps(WidgetTester tester, Finder picture) {
    final bubble = _bubbleOf(tester, picture);
    final path = tester.getRect(
      find
          .textContaining('via F21F')
          .evaluate()
          .map((e) => find.byWidget(e.widget))
          .firstWhere((p) => bubble.contains(tester.getCenter(p))),
    );
    expect(path.left - bubble.left, 12);
    expect(bubble.right - path.right, greaterThanOrEqualTo(12));
  }

  testWidgets('a channel GIF with a long path: the bubble is the GIF\'s '
      'width, square or tall, and the path wraps under it; a text keeps its '
      'room', (tester) async {
    await _gif(tester, 'squareGif001', 480, 480);
    await _gif(tester, 'tallGif00001', 270, 480);
    await open(
      tester,
      _Radio(
        saved: [_surf],
        rows: [
          _post('a', 'g:squareGif001'),
          _post('b', 'g:tallGif00001'),
          _post('c', 'a plain line'),
        ],
      ),
      ChannelChatScreen(channel: _channel),
    );

    expect(find.byType(GifMessage), findsNWidgets(2));
    expectFits(tester, gifOf('squareGif001'), width: 200);
    expectFits(tester, gifOf('tallGif00001'), width: 200 * 270 / 480);
    expectPathWraps(tester, gifOf('squareGif001'));
    expectPathWraps(tester, gifOf('tallGif00001'));
    final text = _bubbleOf(tester, find.text('a plain line'));
    expect(text.width, greaterThan(208), reason: 'its path widens it');
  });

  testWidgets('a channel Short and video with a long path: each bubble is '
      'its picture\'s width; with no picture the link stands alone', (
    tester,
  ) async {
    await _youTube(tester);
    await open(
      tester,
      _Radio(
        saved: [_surf],
        rows: [
          _post('s', _short),
          _post('v', 'Before Saturday $_video'),
          _post('n', 'https://youtu.be/NoPicture01'),
        ],
      ),
      ChannelChatScreen(channel: _channel),
      textScale: 0.5,
    );

    final short = _youTubePicture(_short);
    expect(tester.getSize(short).width, lessThan(240), reason: 'a narrow one');
    expectFits(tester, short);
    expectPathWraps(tester, short);
    expectFits(tester, _youTubePicture(_video));
    expectPathWraps(tester, _youTubePicture(_video));
    expect(_youTubePicture('https://youtu.be/NoPicture01'), findsNothing);
    expectPathWraps(tester, find.text('youtu.be/NoPicture01'));
  });

  testWidgets('a Short with a picture smaller than its box keeps the width '
      'YouTubeThumbnail gives it', (tester) async {
    await _youTube(tester);
    final smallLink = YouTubeLink.find(_smallShort)!;
    await _cache(tester, smallLink.pictureUrls[1], 320, 180);
    await _cache(tester, smallLink.shapeUrl, 270, 480);
    await open(
      tester,
      _Radio(
        saved: [_surf],
        rows: [_post('s', _short), _post('t', _smallShort)],
      ),
      ChannelChatScreen(channel: _channel),
      textScale: 0.5,
    );

    final small = _youTubePicture(_smallShort);
    expect(
      tester.getSize(small).width,
      tester.getSize(_youTubePicture(_short)).width,
      reason: 'the same link, so the same width',
    );
    expectFits(tester, small);
  });

  testWidgets('a channel photo with a long path: the bubble is the photo\'s '
      'width; its Map and Navigate wrap under it', (tester) async {
    await open(
      tester,
      _Radio(
        rows: [
          ChannelMessage(
            senderName: 'Bob',
            text: '📷 Photo #f8',
            timestamp: _at,
            isOutgoing: false,
            status: ChannelMessageStatus.delivered,
            channelIndex: _channel.index,
            messageId: _photo,
            packetHash: 'photo:f8',
            pathBytes: _eightHops,
            pathHashSize: 2,
          ),
        ],
      ),
      ChannelChatScreen(channel: _channel),
    );

    final photo = find.descendant(
      of: find.byType(PhotoMessageCard),
      matching: find.byWidgetPredicate(
        (w) =>
            w is SizedBox &&
            w.width != null &&
            w.width! > 100 &&
            w.width == w.height,
      ),
    );
    expect(photo, findsOneWidget);
    expectFits(tester, photo, width: 240);
    expectPathWraps(tester, photo);
    final pin = tester.getRect(find.byIcon(Icons.place_outlined));
    final at = tester.getRect(find.textContaining('to about'));
    expect(at.left, greaterThan(pin.right), reason: 'the pin beside it');
    final bubble = _bubbleOf(tester, photo);
    expect(
      bubble.right,
      greaterThan(tester.getRect(find.text('Navigate')).right),
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    HeardService.resetForTesting();
  });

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

  testWidgets('a DM GIF, mine or theirs: the bubble is the GIF\'s width', (
    tester,
  ) async {
    await _gif(tester, 'squareGif001', 480, 480);
    await _gif(tester, 'tallGif00001', 270, 480);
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
    expectFits(tester, gifOf('squareGif001'), width: 200);
    expectFits(tester, gifOf('tallGif00001'), width: 200 * 270 / 480);
    expectPathWraps(tester, gifOf('squareGif001'));
  });

  testWidgets('a DM Short: the bubble is its picture\'s width', (tester) async {
    await _youTube(tester);
    await open(
      tester,
      _Radio(saved: [ann], dms: [dm('d3', 'Watch this $_short', mine: false)]),
      ChatScreen(contact: ann),
      textScale: 0.5,
    );

    final short = _youTubePicture(_short);
    expect(tester.getSize(short).width, lessThan(240), reason: 'a narrow one');
    expectFits(tester, short);
    expectPathWraps(tester, short);
  });
}
