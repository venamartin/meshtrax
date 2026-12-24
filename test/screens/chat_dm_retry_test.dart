import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/screens/chat_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Radio extends MeshCoreConnector {
  _Radio(this.rows);
  final List<Message> rows;
  bool linked = true;
  final deleted = <String>[];
  final sent = <String>[];
  final flags = <bool?>[];

  @override
  bool get isConnected => linked;

  @override
  Stream<List<Message>> watchConversation(Contact contact, {int limit = 200}) =>
      Stream.value(rows);

  @override
  Future<void> deleteMessage(Message message, {bool byUser = false}) async {
    deleted.add(message.messageId);
  }

  @override
  Future<void> sendMessage(
    Contact contact,
    String text, {
    bool floodFirst = false,
  }) async {
    sent.add(text);
  }

  @override
  Future<void> setContactFlags(
    Contact contact, {
    bool? isFavorite,
    bool? teleBase,
    bool? teleLoc,
    bool? teleEnv,
    bool? remoteCli,
  }) async {
    flags.add(teleBase);
  }
}

final _peerKey = Uint8List.fromList(List.generate(32, (i) => 0x5B + i));
final _peer = Contact(
  publicKey: _peerKey,
  name: 'Bob',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime.now(),
);

final _failed = Message(
  senderKey: _peerKey,
  text: 'Meet at the bridge',
  timestamp: DateTime.now(),
  isOutgoing: true,
  status: MessageStatus.failed,
  messageId: 'm1',
);

// Review, 2026-12-22.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  Future<_Radio> open(
    WidgetTester tester, {
    bool linked = true,
    Contact? contact,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final radio = _Radio([_failed])..linked = linked;
    addTearDown(radio.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider.value(value: AppSettingsService()),
          ChangeNotifierProvider.value(value: UiViewStateService()),
          ChangeNotifierProvider.value(value: ChatTextScaleService()),
          ChangeNotifierProvider.value(value: PathGraphService()),
          ChangeNotifierProvider.value(value: MessageRetryService()),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          // The test font is wider than the phone's: the dialog's rows fit
          // as they do there.
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(0.9)),
            child: child!,
          ),
          home: ChatScreen(contact: contact ?? _peer),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return radio;
  }

  /// The chat's double-tap (zoom reset) holds every tap for this long.
  Future<void> tapBubble(WidgetTester tester) async {
    await tester.tap(find.text('Meet at the bridge'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  testWidgets('a failed DM tapped with no radio stays, and says why', (
    tester,
  ) async {
    final radio = await open(tester, linked: false);
    await tapBubble(tester);
    expect(radio.deleted, isEmpty);
    expect(radio.sent, isEmpty);
    expect(
      find.text('Not connected to a radio. Message not sent.'),
      findsOneWidget,
    );
  });

  testWidgets('with the radio, it goes again once, however often tapped '
      'before its bubble goes', (tester) async {
    final radio = await open(tester);
    await tapBubble(tester);
    // The list here never drops the old bubble: as when the database is
    // slow to say it went.
    await tapBubble(tester);
    expect(radio.deleted, ['m1']);
    expect(radio.sent, ['Meet at the bridge']);
  });

  // A switch flipped in Contact settings was saved only by Close.
  testWidgets('Contact settings are saved when a tap outside closes them', (
    tester,
  ) async {
    final radio = await open(
      tester,
      contact: _peer.copyWith(flags: contactFlagTeleBase),
    );
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contact Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Telemetry Base'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Contact Settings'), findsNothing);
    expect(radio.flags, [false]);
  });
}
