import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
import 'package:meshtrax/services/photo_store.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/photo_message_card.dart';

// The owner, 2026-12-11: a photo's bubble had a text bubble's padding, wider
// than a GIF's or a YouTube picture's. It now fills its bubble but for the
// same thin edge, and the lines under it keep a text's room.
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
const _mine = '1796351621885_302737453_photof7';
const _theirs = '1796351621886_302737454_photof8';

ChannelMessage _photo(String id, {required bool mine}) => ChannelMessage(
  senderName: mine ? 'Base' : 'Bob',
  text: '📷 Photo #${id.substring(id.length - 2)}',
  timestamp: DateTime.now(),
  isOutgoing: mine,
  status: ChannelMessageStatus.delivered,
  channelIndex: 1,
  messageId: id,
  packetHash: 'photo:${id.substring(id.length - 2)}',
);

void main() {
  late Directory tmp;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tmp = Directory.systemTemp.createTempSync('photo-edge');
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
    for (final (id, mine) in [(_mine, true), (_theirs, false)]) {
      File('${photos.path}/$id.aeic').writeAsBytesSync([1, 2, 3]);
      final record = PhotoRecord(
        messageId: id,
        bytes: 3,
        packets: 4,
        outgoing: mine,
        tag: 'Ridge top',
      )..flagged = false;
      File('${photos.path}/$id.json')
          .writeAsStringSync(jsonEncode(record.toJson()));
    }
    await PhotoStore.instance.load();
  });

  tearDownAll(() => tmp.deleteSync(recursive: true));

  testWidgets('a photo fills its bubble but for a thin edge, as a GIF '
      'does; the lines under it keep a text\'s room', (tester) async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    PhotoMesh.sending.value = {
      _mine: (
        step: PhotoSendStep.sending,
        packet: 2,
        packets: 6,
        repair: false,
        error: null,
        copies: 0,
        passedOn: false,
      ),
    };
    addTearDown(() => PhotoMesh.sending.value = const {});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final settings = AppSettingsService();
    await settings.setEnableMessageTracing(true);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(
            value: _Radio([
              _photo(_theirs, mine: false),
              _photo(_mine, mine: true),
            ]),
          ),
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
    // The sending line's spinner never settles.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final pictures = find.descendant(
      of: find.byType(PhotoMessageCard),
      matching: find.byWidgetPredicate(
        (w) =>
            w is SizedBox &&
            w.width != null &&
            w.width! > 100 &&
            w.width == w.height,
      ),
    );
    expect(pictures, findsNWidgets(2));
    for (final picture in pictures.evaluate()) {
      final photo = tester.getRect(find.byWidget(picture.widget));
      final bubble = tester.getRect(
        find
            .ancestor(
              of: find.byWidget(picture.widget),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Container &&
                    w.decoration is BoxDecoration &&
                    (w.decoration! as BoxDecoration).color != null,
              ),
            )
            .first,
      );
      expect(photo.left - bubble.left, 4);
      expect(bubble.right - photo.right, 4);
    }

    final mine = tester.getRect(
      find
          .descendant(
            of: find.byWidgetPredicate(
              (w) => w is PhotoMessageCard && w.messageId == _mine,
            ),
            matching: pictures,
          )
          .first,
    );
    final line = tester.getRect(
      find
          .ancestor(
            of: find.textContaining('Packet 2 of 6'),
            matching: find.byType(SizedBox),
          )
          .first,
    );
    expect(line.left - mine.left, 8);
    expect(mine.right - line.right, 8);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    HeardService.resetForTesting();
  });
}
