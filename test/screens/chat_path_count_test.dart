import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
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

// The owner, 2026-12-12: a long path is hard to count by eye, so it ends
// with its hop count; and a long-press copies it as one line to send back
// to whoever asked how their message got here.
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

  @override
  Contact? contactByKeyPrefix4(Uint8List key4Bytes) {
    for (final c in saved) {
      if (c.publicKey.length >= 4 &&
          listEquals(c.publicKey.sublist(0, 4), key4Bytes)) {
        return c;
      }
    }
    return null;
  }
}

final _channel = Channel(index: 1, name: '#trip', psk: Uint8List(16));
final _twoHops = Uint8List.fromList([0xA2, 0x77, 0xBE, 0xEF]);
final _at = DateTime(2026, 12, 12, 11, 21);

Contact _contact(String name, int seed, int type) => Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => seed + i)),
  name: name,
  type: type,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: _at,
);

ChannelMessage _post(String id, {bool mine = false, Uint8List? path}) =>
    ChannelMessage(
      senderName: mine ? 'Me' : 'Bob',
      text: 'post $id',
      timestamp: _at,
      isOutgoing: mine,
      status: ChannelMessageStatus.sent,
      channelIndex: _channel.index,
      messageId: id,
      pathBytes: path,
      pathHashSize: 2,
    );

void main() {
  String? copied;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    copied = null;
  });

  Future<void> open(WidgetTester tester, _Radio radio, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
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

  /// The message's menu, as a right-click opens it: the tests run on a
  /// desktop, where a long press on the text selects it.
  Future<void> menuOf(WidgetTester tester, String text) async {
    final mouse = await tester.startGesture(
      tester.getCenter(find.text(text)),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await mouse.up();
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
  }

  testWidgets('a channel post: the via line ends with its hops, and Copy '
      'path copies them; never for my own posts or one heard direct', (
    tester,
  ) async {
    await open(
      tester,
      _Radio(
        rows: [
          _post('a', path: _twoHops),
          _post('b', mine: true, path: _twoHops),
          _post('c'),
        ],
      ),
      ChannelChatScreen(channel: _channel),
    );
    expect(find.text('via A277,​BEEF (2)'), findsNWidgets(2));

    await menuOf(tester, 'post a');
    await tester.tap(find.text('Copy path'));
    await tester.pumpAndSettle();
    expect(copied, 'Bob → me, 2 hops: A277 › BEEF');

    await menuOf(tester, 'post b');
    expect(find.text('Copy path'), findsNothing, reason: 'my own post');
    await close(tester);
    await menuOf(tester, 'post c');
    expect(find.text('Copy path'), findsNothing, reason: 'heard direct');
  });

  testWidgets('a DM: the count, and Copy path names who sent it', (
    tester,
  ) async {
    final ann = _contact('Ann', 0x30, advTypeChat);
    await open(
      tester,
      _Radio(
        saved: [ann],
        dms: [
          Message(
            senderKey: ann.publicKey,
            text: 'hello',
            timestamp: _at,
            isOutgoing: false,
            status: MessageStatus.delivered,
            messageId: 'd1',
            pathLength: 2,
            pathBytes: _twoHops,
            pathHashSize: 2,
            pathFromPacket: true,
          ),
        ],
      ),
      ChatScreen(contact: ann),
    );
    expect(find.text('via A277,​BEEF (2)'), findsOneWidget);
    await menuOf(tester, 'hello');
    await tester.tap(find.text('Copy path'));
    await tester.pumpAndSettle();
    expect(copied, 'Ann → me, 2 hops: A277 › BEEF');
  });

  testWidgets('a room post: its path is the room\'s push to us, so Copy path '
      'names the room, not the post\'s author', (tester) async {
    final room = _contact('Hilltop', 0x60, advTypeRoom);
    final ann = _contact('Ann', 0x30, advTypeChat);
    await open(
      tester,
      _Radio(
        saved: [room, ann],
        dms: [
          Message(
            senderKey: room.publicKey,
            text: 'from the room',
            timestamp: _at,
            isOutgoing: false,
            status: MessageStatus.delivered,
            messageId: 'r1',
            pathLength: 2,
            pathBytes: _twoHops,
            pathHashSize: 2,
            pathFromPacket: true,
            fourByteRoomContactKey: ann.publicKey.sublist(0, 4),
          ),
        ],
      ),
      ChatScreen(contact: room),
    );
    expect(find.text('Ann'), findsWidgets, reason: 'the post is Ann\'s');
    await menuOf(tester, 'from the room');
    await tester.tap(find.text('Copy path'));
    await tester.pumpAndSettle();
    expect(copied, 'Hilltop → me, 2 hops: A277 › BEEF');
  });
}
