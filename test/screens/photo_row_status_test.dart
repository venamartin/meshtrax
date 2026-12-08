import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxheard/traxheard.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/screens/channel_chat_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/heard_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/photo_mesh.dart';
import 'package:meshtrax/services/photo_reassembler.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/message_status_icon.dart';

// Owner, 2026-12-03: while a photo of mine goes, its row's repeat count,
// check and ear are the packet going's, from each packet afresh, so an ear
// or a count from a packet before doesn't read as the one going; once the
// last packet is done, they are the photo's.
class _Radio extends MeshCoreConnector {
  _Radio(this.rows);
  final List<ChannelMessage> rows;

  @override
  bool get isConnected => true;

  @override
  Stream<List<ChannelMessage>> watchChannelMessages(
    Channel channel, {
    int limit = 200,
  }) => Stream.value(rows);
}

final _channel = Channel(index: 1, name: '#trip', psk: Uint8List(16));
const _id = '1796351621885_302737453_photof7';

final _photo = ChannelMessage(
  senderName: 'Base',
  text: '📷 Photo #f7',
  timestamp: DateTime.now(),
  isOutgoing: true,
  status: ChannelMessageStatus.delivered,
  channelIndex: 1,
  messageId: _id,
  packetHash: 'photo:f7',
  repeatCount: 5,
);

void _going(int packet, {int copies = 0, bool passedOn = false}) =>
    PhotoMesh.sending.value = {
      _id: (
        step: passedOn ? PhotoSendStep.observers : PhotoSendStep.sending,
        packet: packet,
        packets: 5,
        repair: packet == 5,
        error: null,
        copies: copies,
        passedOn: passedOn,
      ),
    };

/// Observers heard packet [index] (from 0) of the photo.
void _heard(int index, String observer) => HeardService.instance.heardForTest(
  HeardService.photoPacketId(_id, index),
  [Sighting(observer: observer)],
);

Finder _icon(IconData icon) => find.byIcon(icon);
Finder _cornerCheck({required bool delivered}) => find.byWidgetPredicate(
  (w) => w is MessageStatusIcon && w.isAcked && w.isDelivered == delivered,
);
final _ear = _icon(Icons.hearing);
Finder _count(int n) => find.descendant(
  of: find.ancestor(of: _icon(Icons.repeat), matching: find.byType(Row)),
  matching: find.text('$n'),
);

/// Lets the radio's batched notify go and stops the observer checks, so no
/// timer outlives the test.
Future<void> _finish(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  HeardService.resetForTesting();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'heard_check_enabled': true,
      'heard_check_server': 'https://corescope.stonekitty.net',
    });
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    PhotoMesh.sending.value = const {};
  });

  tearDown(() {
    PhotoMesh.sending.value = const {};
    HeardService.resetForTesting();
  });

  Future<void> open(
    WidgetTester tester, {
    required bool tracing,
    List<ChannelMessage>? rows,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final radio = _Radio(rows ?? [_photo]);
    HeardService.resetForTesting();
    HeardService.instance.attach(radio);
    expect(HeardService.instance.startPhoto(_id), isTrue);
    for (var i = 0; i < 5; i++) {
      HeardService.instance.trackPhotoPacket(
        _id,
        i,
        Uint8List(16),
        0xFF00,
        Uint8List.fromList([i, 1, 2, 3]),
      );
    }
    final settings = AppSettingsService();
    await settings.setEnableMessageTracing(tracing);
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
          home: ChannelChatScreen(channel: _channel),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('with tracing on, the repeat count, check and ear follow the '
      'packet going, and are the photo\'s once it is done', (tester) async {
    _going(1);
    await open(tester, tracing: true);
    expect(_icon(Icons.repeat), findsNothing);
    expect(_icon(Icons.check), findsOneWidget);
    expect(_icon(Icons.done_all), findsNothing);

    _going(1, copies: 1, passedOn: true);
    await tester.pump();
    expect(_count(1), findsOneWidget);
    expect(_icon(Icons.done_all), findsOneWidget);
    expect(_ear, findsNothing);

    _heard(0, 'Ridge');
    await tester.pump();
    expect(_ear, findsOneWidget);

    // Packet 2 starts afresh: packet 1's copy and ear aren't its.
    _going(2);
    await tester.pump();
    expect(_icon(Icons.repeat), findsNothing);
    expect(_icon(Icons.check), findsOneWidget);
    expect(_ear, findsNothing);

    _going(2, copies: 2, passedOn: true);
    _heard(1, 'Peak');
    await tester.pump();
    expect(_count(2), findsOneWidget);
    expect(_icon(Icons.done_all), findsOneWidget);
    expect(_ear, findsOneWidget);

    // Done: the photo's five copies, its check, and the ear of any packet.
    PhotoMesh.sending.value = const {};
    await tester.pump();
    expect(_count(5), findsOneWidget);
    expect(_icon(Icons.done_all), findsOneWidget);
    expect(_ear, findsOneWidget);
    expect(
      tester.widget<Icon>(_ear).semanticLabel,
      tester.element(_ear).l10n.chat_heardBy(2),
    );
    await _finish(tester);
  });

  testWidgets('with tracing off, the check on the photo and its ear follow '
      'the packet going', (tester) async {
    _going(1, copies: 1, passedOn: true);
    await open(tester, tracing: false);
    _heard(0, 'Ridge');
    await tester.pump();
    expect(_cornerCheck(delivered: true), findsOneWidget);
    expect(_ear, findsOneWidget);

    _going(2);
    await tester.pump();
    expect(_cornerCheck(delivered: false), findsOneWidget);
    expect(_cornerCheck(delivered: true), findsNothing);
    expect(_ear, findsNothing);
    await _finish(tester);
  });

  // Owner, 2026-12-05: a photo seen later could no longer be asked for.
  testWidgets('the line of a photo that came incomplete offers Ask for the '
      'rest while this phone keeps what came', (tester) async {
    final since = DateTime.now().subtract(const Duration(hours: 2));
    final line = ChannelMessage(
      senderName: 'Bob',
      text: '📷 Photo 3a incomplete: 3 of 4 packets',
      timestamp: since,
      isOutgoing: false,
      status: ChannelMessageStatus.sent,
      channelIndex: 1,
      messageId: 'incomplete-3a',
      packetHash: 'photo-incomplete:beef:58:${since.millisecondsSinceEpoch}',
    );
    PhotoMesh.receiving.value = [
      (
        key: const ImageStreamKey(
          senderPrefix: 0xBEEF,
          imgId: 0x3a,
          channelIndex: 1,
        ),
        senderName: 'Bob',
        received: 3,
        total: 4,
        lost: 1,
        canAsk: true,
        askableAt: null,
        asking: false,
        othersAsked: false,
        asked: 0,
        incompleteSince: since,
      ),
    ];
    addTearDown(() => PhotoMesh.receiving.value = const []);
    await open(tester, tracing: false, rows: [line]);
    expect(find.text('Ask for the rest'), findsOneWidget);

    // What came is no longer kept: the line stays, with nothing to ask.
    PhotoMesh.receiving.value = const [];
    await tester.pump();
    expect(find.text('Ask for the rest'), findsNothing);
    await _finish(tester);
  });
}
