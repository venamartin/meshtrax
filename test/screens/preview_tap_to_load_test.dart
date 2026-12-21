import 'dart:io';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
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

// A GIF or YouTube preview on Public and hashtag channels, or from a sender
// who isn't a saved contact, loads on a tap. The user's own, and saved
// contacts' on private channels and in DMs, load at once. The settings
// switches still turn previews off.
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

/// No internet: every picture asked for is written down, then fails.
class _Offline implements HttpClient {
  final asked = <String>[];

  @override
  Future<HttpClientRequest> getUrl(Uri url) {
    asked.add(url.host);
    return Future.error(const SocketException('offline'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _public = Channel.fromHex(0, '', Channel.publicChannelPsk);
final _camp = Channel(
  index: 2,
  name: 'Camp crew',
  psk: Uint8List.fromList(List.generate(16, (i) => 0x70 + i)),
);
final _at = DateTime.now().subtract(const Duration(minutes: 1));

Contact _contact(String name, int seed) => Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => seed + i)),
  name: name,
  type: advTypeChat,
  pathLength: 0,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: _at,
);

final _ann = _contact('Ann', 0x30);

ChannelMessage _post(
  Channel channel,
  String id,
  String text, {
  String sender = 'Ana',
  bool mine = false,
}) => ChannelMessage(
  senderName: sender,
  text: text,
  timestamp: _at,
  isOutgoing: mine,
  status: ChannelMessageStatus.sent,
  channelIndex: channel.index,
  messageId: id,
);

Message _dm(String id, String text) => Message(
  senderKey: _ann.publicKey,
  text: text,
  timestamp: _at,
  isOutgoing: false,
  status: MessageStatus.delivered,
  messageId: id,
);

void main() {
  late Directory tmp;
  late _Offline offline;

  setUpAll(() {
    tmp = Directory.systemTemp.createTempSync('preview-tap');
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
  });

  tearDownAll(() => tmp.deleteSync(recursive: true));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  tearDown(() => PaintingBinding.instance.imageCache.clear());

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  // The chat's zoom listens for a double tap: a tap counts once that time
  // has passed.
  Future<void> tapped(WidgetTester tester) async {
    await tester.pump(kDoubleTapTimeout);
    await settle(tester);
  }

  Future<void> open(
    WidgetTester tester,
    _Radio radio,
    Widget screen, {
    UiViewStateService? view,
  }) async {
    offline = _Offline();
    debugNetworkImageHttpClientProvider = () => offline;
    addTearDown(() => debugNetworkImageHttpClientProvider = null);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider.value(value: AppSettingsService()),
          ChangeNotifierProvider.value(value: view ?? UiViewStateService()),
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
    await settle(tester);
  }

  testWidgets('a GIF on Public loads on a tap, that one only', (tester) async {
    await open(
      tester,
      _Radio(
        rows: [
          _post(_public, 'a', 'g:publicGif0001'),
          _post(_public, 'b', 'g:publicGif0002', sender: 'Bo'),
        ],
      ),
      ChannelChatScreen(channel: _public),
    );

    expect(find.text('Tap to load GIF'), findsNWidgets(2));
    expect(offline.asked, isEmpty);

    await tester.tap(find.text('Tap to load GIF').first);
    await tapped(tester);
    expect(offline.asked, ['media.giphy.com']);
    expect(find.text('Tap to load GIF'), findsOneWidget);
  });

  testWidgets('a YouTube link on Public loads its picture on a tap; the link '
      'shows', (tester) async {
    await open(
      tester,
      _Radio(rows: [_post(_public, 'y', 'https://youtu.be/PublicVid01')]),
      ChannelChatScreen(channel: _public),
    );

    expect(find.text('Tap to load preview'), findsOneWidget);
    expect(find.text('youtu.be/PublicVid01'), findsOneWidget);
    expect(offline.asked, isEmpty);

    await tester.tap(find.text('Tap to load preview'));
    await tapped(tester);
    expect(offline.asked, contains('i.ytimg.com'));
    expect(find.text('Tap to load preview'), findsNothing);
  });

  testWidgets('each tap-to-load is a flat button at least 48 tall, in a '
      'bubble and in a quote', (tester) async {
    await open(
      tester,
      _Radio(
        rows: [
          _post(_public, 'g', 'g:tileGif00001'),
          _post(_public, 'y', 'https://youtu.be/TileVideo01'),
          ChannelMessage(
            senderName: 'Bo',
            text: 'Ha',
            timestamp: _at,
            isOutgoing: false,
            status: ChannelMessageStatus.sent,
            channelIndex: _public.index,
            messageId: 'r',
            replyToSenderName: 'Ana',
            replyToText: 'g:quotedGif001',
          ),
        ],
      ),
      ChannelChatScreen(channel: _public),
    );

    for (final (label, count) in [
      ('Tap to load GIF', 2),
      ('Tap to load preview', 1),
    ]) {
      final buttons = find.ancestor(
        of: find.text(label),
        matching: find.byType(TextButton),
      );
      expect(buttons, findsNWidgets(count), reason: label);
      for (final button in buttons.evaluate()) {
        final found = find.byWidget(button.widget);
        expect(tester.getSize(found).height, greaterThanOrEqualTo(48));
        final material = tester.widget<Material>(
          find.descendant(of: found, matching: find.byType(Material)).first,
        );
        expect(material.elevation, 0, reason: '$label: flat');
      }
    }
  });

  testWidgets('my own GIF on Public loads at once', (tester) async {
    await open(
      tester,
      _Radio(rows: [_post(_public, 'm', 'g:ownPublicGif1', mine: true)]),
      ChannelChatScreen(channel: _public),
    );

    expect(find.text('Tap to load GIF'), findsNothing);
    expect(offline.asked, ['media.giphy.com']);
  });

  testWidgets('on a private channel a saved contact\'s GIF loads at once; '
      'anyone else\'s on a tap', (tester) async {
    await open(
      tester,
      _Radio(
        saved: [_contact('Bo', 0x50)],
        rows: [
          _post(_camp, 'c', 'g:campContact01', sender: 'Bo'),
          _post(_camp, 'd', 'g:campOther0001', sender: 'Cy'),
        ],
      ),
      ChannelChatScreen(channel: _camp),
    );

    expect(find.text('Tap to load GIF'), findsOneWidget);
    expect(offline.asked, ['media.giphy.com']);
  });

  testWidgets('a saved contact\'s GIF on Public loads on a tap', (
    tester,
  ) async {
    await open(
      tester,
      _Radio(
        saved: [_contact('Bo', 0x50)],
        rows: [_post(_public, 'e', 'g:publicBoGif01', sender: 'Bo')],
      ),
      ChannelChatScreen(channel: _public),
    );

    expect(find.text('Tap to load GIF'), findsOneWidget);
    expect(offline.asked, isEmpty);
  });

  testWidgets('a saved contact\'s DM GIF and YouTube picture load at once', (
    tester,
  ) async {
    await open(
      tester,
      _Radio(
        saved: [_ann],
        dms: [
          _dm('d1', 'g:contactDmGif1'),
          _dm('d2', 'https://youtu.be/ContactVid1'),
        ],
      ),
      ChatScreen(contact: _ann),
    );

    expect(find.text('Tap to load GIF'), findsNothing);
    expect(find.text('Tap to load preview'), findsNothing);
    expect(offline.asked, containsAll(['media.giphy.com', 'i.ytimg.com']));
  });

  testWidgets('a DM from someone who isn\'t a saved contact loads on a tap', (
    tester,
  ) async {
    await open(
      tester,
      _Radio(dms: [_dm('d3', 'g:unsavedDmGif1')]),
      ChatScreen(contact: _ann),
    );

    expect(find.text('Tap to load GIF'), findsOneWidget);
    expect(offline.asked, isEmpty);
  });

  testWidgets('with GIFs and YouTube pictures off, nothing loads', (
    tester,
  ) async {
    final view = UiViewStateService();
    view.setRenderGifs(false);
    view.setYouTubeThumbnails(false);
    await open(
      tester,
      _Radio(
        saved: [_ann],
        dms: [
          _dm('d4', 'g:offDmGif00001'),
          _dm('d5', 'https://youtu.be/OffVideo001'),
        ],
      ),
      ChatScreen(contact: _ann),
      view: view,
    );

    expect(find.text('Tap to load GIF'), findsNothing);
    expect(find.text('Tap to load preview'), findsNothing);
    expect(offline.asked, isEmpty);
  });
}
