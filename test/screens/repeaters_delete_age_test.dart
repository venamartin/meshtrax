import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/screens/repeaters_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

// Owner, 2026-12-16: "In manage repeaters. We need a delete older than in
// multiples of 48 hrs. Also a count of how many."
class _Radio extends MeshCoreConnector {
  final removed = <String>[];

  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (data[0] == cmdRemoveContact) {
      removed.add(pubKeyToHex(data.sublist(1, 33)));
    }
  }
}

Uint8List _key(int seed) =>
    Uint8List.fromList(List.generate(32, (i) => (seed + i) & 0xFF));

/// The radio's record of a contact it last heard [ago].
Uint8List _record(
  int seed,
  String name,
  Duration ago, {
  int type = advTypeRepeater,
  bool favorite = false,
}) {
  final secs = DateTime.now().subtract(ago).millisecondsSinceEpoch ~/ 1000;
  Uint8List u32(int v) =>
      (ByteData(4)..setUint32(0, v, Endian.little)).buffer.asUint8List();
  final nameBytes = Uint8List(maxNameSize)
    ..setRange(0, name.length, name.codeUnits);
  return (BytesBuilder()
        ..addByte(respCodeContact)
        ..add(_key(seed))
        ..addByte(type)
        ..addByte(favorite ? contactFlagFavorite : 0)
        ..addByte(0xFF)
        ..add(Uint8List(maxPathSize))
        ..add(nameBytes)
        ..add(u32(secs))
        ..add(Uint8List(8))
        ..add(u32(secs)))
      .toBytes();
}

const _hilltop = 0x10, _ridge = 0x20, _valley = 0x30, _mill = 0x40;

Future<void> _download(_Radio radio) async {
  await radio.getContacts();
  radio.handleFrameForTest([respCodeContactsStart, 6, 0, 0, 0]);
  for (final record in [
    _record(_hilltop, 'Hilltop', const Duration(hours: 1)),
    _record(_ridge, 'Ridge', const Duration(hours: 72)),
    _record(_valley, 'Valley', const Duration(hours: 120)),
    _record(_mill, 'Old mill', const Duration(days: 20)),
    _record(0x50, 'Tower', const Duration(days: 20), favorite: true),
    _record(0x60, 'Alice', const Duration(days: 20), type: advTypeChat),
  ]) {
    radio.handleFrameForTest(record);
  }
  radio.handleFrameForTest([respCodeEndOfContacts, 0, 0, 0, 0]);
}

String _hex(int seed) => pubKeyToHex(_key(seed));

void main() {
  late _Radio radio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    radio = _Radio();
  });

  group('which repeaters go', () {
    setUp(() => _download(radio));

    test('those last heard more than the age ago, never a favorite', () {
      expect(radio.repeatersToRemove(maxAge: const Duration(hours: 48)), {
        _hex(_ridge),
        _hex(_valley),
        _hex(_mill),
      });
      expect(radio.repeatersToRemove(maxAge: const Duration(hours: 96)), {
        _hex(_valley),
        _hex(_mill),
      });
      expect(radio.repeatersToRemove(), {
        _hex(_hilltop),
        _hex(_ridge),
        _hex(_valley),
        _hex(_mill),
      }, reason: 'any age: all but the favorite, and no person');
    });

    test('heard this run counts, whatever the radio last kept', () {
      // The radio heard its advert just now.
      radio.handleFrameForTest([pushCodeAdvert, ..._key(_mill)]);
      expect(
        radio.repeatersToRemove(maxAge: const Duration(hours: 48)),
        isNot(contains(_hex(_mill))),
      );
    });

    test('Delete takes those and only those', () async {
      await radio.removeRepeaters(maxAge: const Duration(hours: 96));
      expect(radio.removed, unorderedEquals([_hex(_valley), _hex(_mill)]));
      expect(radio.contacts.map((c) => c.name), [
        'Hilltop',
        'Ridge',
        'Tower',
        'Alice',
      ]);
    });
  });

  group('Manage Repeaters', () {
    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await _download(radio);
        // Its batched notice goes out before the clock is the test's.
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
            ChangeNotifierProvider(create: (_) => AppSettingsService()),
            ChangeNotifierProvider(create: (_) => UiViewStateService()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RepeatersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> openDelete(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
    }

    Future<void> slideTo(WidgetTester tester, int steps) async {
      tester.widget<Slider>(find.byType(Slider)).onChanged!(steps.toDouble());
      await tester.pump();
    }

    FilledButton deleteButton(WidgetTester tester) =>
        tester.widget(find.widgetWithText(FilledButton, 'Delete'));

    testWidgets('counts the repeaters, and those a search leaves', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('5 repeaters'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Hill');
      await tester.pump();
      expect(find.text('1 of 5 repeaters'), findsOneWidget);
    });

    testWidgets('Delete steps by 48 hours and counts what each step takes', (
      tester,
    ) async {
      await open(tester);
      await openDelete(tester);
      expect(find.text('48 h (2 days)'), findsOneWidget);
      expect(find.text('3 of 5 repeaters'), findsOneWidget);
      expect(find.text('Favorites are kept.'), findsOneWidget);

      await slideTo(tester, 2);
      expect(find.text('96 h (4 days)'), findsOneWidget);
      expect(find.text('2 of 5 repeaters'), findsOneWidget);

      await slideTo(tester, 0);
      expect(find.text('Any age'), findsOneWidget);
      expect(find.text('4 of 5 repeaters'), findsOneWidget);

      await slideTo(tester, 15);
      expect(find.text('720 h (30 days)'), findsOneWidget);
      expect(find.text('0 of 5 repeaters'), findsOneWidget);
      expect(deleteButton(tester).onPressed, isNull, reason: 'none that old');
    });

    testWidgets('Delete takes what the count said', (tester) async {
      await open(tester);
      await openDelete(tester);
      await slideTo(tester, 2);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(radio.removed, unorderedEquals([_hex(_valley), _hex(_mill)]));
      expect(find.text('Deleted 2 repeaters'), findsOneWidget);
      // The connector tells its listeners in a batch.
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('3 repeaters'), findsOneWidget);
    });

    testWidgets('Cancel deletes nothing', (tester) async {
      await open(tester);
      await openDelete(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(radio.removed, isEmpty);
      expect(find.text('5 repeaters'), findsOneWidget);
    });
  });
}
