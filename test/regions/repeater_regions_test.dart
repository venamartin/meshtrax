import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/repeater_regions.dart';
import 'package:meshtrax/screens/repeater_regions_screen.dart';
import 'package:meshtrax/services/region_service.dart';
import 'package:meshtrax/services/repeater_regions_controller.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Region {
  _Region(this.name, this.parent, {this.repeats = true});
  final String name;
  String? parent;
  bool repeats;
}

/// Answers `region` commands as MeshCore's CommonCLI::handleRegionCmd and
/// RegionMap do, replies cut at 159 characters.
class _FakeRepeater {
  final regions = <_Region>[];
  bool noRegionRepeats = true;
  String? own;
  /// Before v1.12: `region` over the mesh gets no reply, the lists `Err - ??`.
  bool tooOld = false;
  /// Before v1.15: a put leaves a new region not repeating, its reply "OK".
  bool oldPut = false;
  bool silent = false;
  /// `region default` gets no reply.
  bool silentDefault = false;

  /// Held until completed, to see what shows before it.
  Completer<void>? holdDefault;
  Completer<void>? holdTree;
  final sent = <String>[];

  static String _cut(String s) => s.length > 159 ? s.substring(0, 159) : s;

  _Region? _byPrefix(String p) {
    for (final r in regions) {
      if (r.name == p) return r;
    }
    for (final r in regions.reversed) {
      if (r.name.startsWith(p)) return r;
    }
    return null;
  }

  void _tree(StringBuffer out, String? parent, int depth) {
    for (final r in regions.where((r) => r.parent == parent)) {
      out.write('${' ' * depth}${r.name}${r.repeats ? ' F' : ''}\n');
      _tree(out, r.name, depth + 1);
    }
  }

  String _list(bool allowed) {
    final out = <String>[];
    var len = 0;
    if (noRegionRepeats == allowed) {
      out.add('*');
      len = 2;
    }
    for (final r in regions.where((r) => r.repeats == allowed)) {
      if (len + r.name.length + 2 < 160) {
        out.add(r.name);
        len += r.name.length + 1;
      }
    }
    return out.isEmpty ? '-none-' : out.join(',');
  }

  Future<String> call(String command) async {
    sent.add(command);
    if (silent) throw TimeoutException('no reply');
    final p = command.split(' ');
    if (command == 'region') {
      await holdTree?.future;
      if (tooOld) throw TimeoutException('no reply');
      final out = StringBuffer('*^${noRegionRepeats ? ' F' : ''}\n');
      _tree(out, null, 1);
      return _cut(out.toString());
    }
    switch (p[1]) {
      case 'list':
        return tooOld ? 'Err - ??' : _list(p[2] == 'allowed');
      case 'save':
        return 'OK';
      case 'default':
        if (p.length == 2) {
          await holdDefault?.future;
          if (silentDefault) throw TimeoutException('no reply');
          return ' default scope is ${own ?? '<null>'}';
        }
        if (p[2] == '<null>') {
          own = null;
          return ' default scope is now <null>';
        }
        final r = _byPrefix(p[2]) ?? (regions..add(_Region(p[2], null))).last;
        r.repeats = true;
        own = r.name;
        return ' default scope is now ${r.name}';
      case 'allowf' || 'denyf':
        final on = p[1] == 'allowf';
        if (p[2] == '*') {
          noRegionRepeats = on;
          return 'OK';
        }
        final r = _byPrefix(p[2]);
        if (r == null) return 'Err - unknown region';
        r.repeats = on;
        return 'OK';
      case 'put':
        // A full table: putRegion returns NULL.
        if (p[2] == 'full') return 'Err - unable to put';
        String? parent;
        if (p.length >= 4 && p[3] != '*') {
          final found = _byPrefix(p[3]);
          if (found == null) return 'Err - unknown parent';
          parent = found.name;
        }
        final existing = regions.where((r) => r.name == p[2]).firstOrNull;
        if (existing != null) {
          if (parent == existing.name) return 'Err - unable to put';
          existing.parent = parent;
          if (!oldPut) existing.repeats = true;
        } else {
          regions.add(_Region(p[2], parent, repeats: !oldPut));
        }
        return oldPut ? 'OK' : 'OK - (flood allowed)';
      case 'remove':
        final r = regions.where((r) => r.name == p[2]).firstOrNull;
        if (r == null) return 'Err - not found';
        if (regions.any((c) => c.parent == r.name)) return 'Err - not empty';
        regions.remove(r);
        return 'OK';
    }
    return 'Err - ??';
  }
}

List<String> _names(RepeaterRegionsController c) =>
    [for (final r in c.regions.regions) r.name];

RepeaterRegion _region(RepeaterRegionsController c, String name) =>
    c.regions.regions.singleWhere((r) => r.name == name);

void main() {
  group('reading the firmware listing', () {
    test('nests by indent, F marks repeated, ^ and # are dropped', () {
      final regions = RepeaterRegions.parse(
        tree: '*^ F\n bayarea F\n  sf\n  #marin F\n la F\n',
        allowed: '*,bayarea,marin,la',
      );
      expect(regions.noRegionRepeats, isTrue);
      expect([for (final r in regions.regions) r.name],
          ['bayarea', 'sf', 'marin', 'la']);
      final sf = regions.regions[1];
      expect(sf.parent, 'bayarea');
      expect(sf.depth, 1);
      expect(sf.repeats, isFalse);
      expect(regions.regions.last.parent, isNull);
      expect(regions.mayBeIncomplete, isFalse);
    });

    test('no region refused: * without F', () {
      final regions = RepeaterRegions.parse(tree: '*^\n sf F\n', allowed: 'sf');
      expect(regions.noRegionRepeats, isFalse);
    });

    test('a cut listing is filled in from the name lists', () {
      final tree = '*^ F\n${[
        for (var i = 0; i < 20; i++) ' region$i F\n',
      ].join()}';
      final regions = RepeaterRegions.parse(
        tree: tree.substring(0, 159),
        allowed: '*,${[for (var i = 0; i < 20; i++) 'region$i'].join(',')}',
        denied: 'quiet',
      );
      expect(regions.regions, hasLength(21));
      expect(regions.regions.last.name, 'quiet');
      expect(regions.regions.last.repeats, isFalse);
      expect(regions.mayBeIncomplete, isTrue,
          reason: 'the allowed list is as long as a cut reply');
    });

    test('the default replies', () {
      expect(RepeaterRegions.parseDefault(' default scope is <null>'), isNull);
      expect(RepeaterRegions.parseDefault(' default scope is #sf'), 'sf');
      expect(RepeaterRegions.parseNameList('-none-'), isEmpty);
    });
  });

  group('the controller against a repeater', () {
    late _FakeRepeater repeater;
    late RepeaterRegionsController c;

    setUp(() {
      repeater = _FakeRepeater()
        ..regions.addAll([
          _Region('bayarea', null),
          _Region('sf', 'bayarea', repeats: false),
          _Region('la', null),
        ])
        ..own = 'bayarea';
      c = RepeaterRegionsController(repeater.call);
    });

    test('reads regions, repeats and its own region', () async {
      await c.load();
      expect(c.status, RepeaterRegionsStatus.ready);
      expect(_names(c), ['bayarea', 'sf', 'la']);
      expect(_region(c, 'sf').repeats, isFalse);
      expect(c.ownRegion, 'bayarea');
      expect(repeater.sent, ['region', 'region default']);
    });

    test('the list shows before its own region comes', () async {
      repeater.holdDefault = Completer();
      final loading = c.load();
      await pumpEventQueue();
      expect(c.status, RepeaterRegionsStatus.ready);
      expect(_names(c), ['bayarea', 'sf', 'la']);
      expect(c.ownRegionRead, isFalse);
      repeater.holdDefault!.complete();
      await loading;
      expect(c.ownRegionRead, isTrue);
      expect(c.ownRegion, 'bayarea');
    });

    test('nothing can be changed until its own region is in', () async {
      repeater.holdDefault = Completer();
      final loading = c.load();
      await pumpEventQueue();
      expect(c.busy, isTrue);
      final sentSoFar = repeater.sent.length;
      expect(await c.setRepeats('la', false), isFalse);
      await c.load();
      expect(repeater.sent, hasLength(sentSoFar),
          reason: 'neither the change nor a second read went out');
      repeater.holdDefault!.complete();
      await loading;
      expect(c.busy, isFalse);
      expect(await c.setRepeats('la', false), isTrue);
    });

    test('its own region not answering keeps the list', () async {
      repeater.silentDefault = true;
      await c.load();
      expect(c.status, RepeaterRegionsStatus.ready);
      expect(_names(c), ['bayarea', 'sf', 'la']);
      expect(c.ownRegionRead, isFalse);
      expect(c.ownRegionLost, isTrue);
      expect(c.busy, isFalse);

      repeater.silent = true;
      expect(await c.setRepeats('la', false), isFalse);
      expect(c.problem, RepeaterRegionsProblem.noAnswer);

      repeater
        ..silent = false
        ..silentDefault = false;
      repeater.sent.clear();
      await c.readOwnRegion();
      expect(c.problem, isNull, reason: "the last change's problem is old");
      expect(repeater.sent, ['region default'], reason: 'only it, not the list');
      expect(c.ownRegionRead, isTrue);
      expect(c.ownRegionLost, isFalse);
      expect(c.ownRegion, 'bayarea');
    });

    test('a silent repeater is asked for the name list only once', () async {
      final once = <String>[];
      final many = <String>[];
      repeater.silent = true;
      final c = RepeaterRegionsController(
        (command) {
          many.add(command);
          return repeater.call(command);
        },
        sendOnce: (command) {
          once.add(command);
          return repeater.call(command);
        },
      );
      await c.load();
      expect(c.status, RepeaterRegionsStatus.noAnswer);
      expect(many, ['region']);
      expect(once, ['region list allowed']);
    });

    test('too old is told by the one-try name list', () async {
      final once = <String>[];
      repeater.tooOld = true;
      final c = RepeaterRegionsController(
        repeater.call,
        sendOnce: (command) {
          once.add(command);
          return repeater.call(command);
        },
      );
      await c.load();
      expect(c.status, RepeaterRegionsStatus.tooOld);
      expect(once, ['region list allowed']);
    });

    test('nothing can be changed while it reads again after a change',
        () async {
      await c.load();
      repeater.holdTree = Completer();
      final adding = c.add(['marin']);
      await pumpEventQueue();
      expect(repeater.sent.last, 'region');
      expect(c.busy, isTrue, reason: 'still reading the list again');
      repeater.holdTree!.complete();
      await adding;
      expect(c.busy, isFalse);
    });

    test('a refresh clears the last problem', () async {
      await c.load();
      expect(await c.add(['full']), isFalse);
      expect(c.problem, RepeaterRegionsProblem.refused);
      await c.load();
      expect(c.problem, isNull);
      expect(c.refusal, isNull);
    });

    test('a list too long for one reply is filled in from the name lists',
        () async {
      repeater.regions.addAll([
        for (var i = 0; i < 20; i++) _Region('region$i', null),
      ]);
      await c.load();
      expect(repeater.sent, [
        'region',
        'region list allowed',
        'region list denied',
        'region default',
      ]);
      expect(_region(c, 'sf').repeats, isFalse);
    });

    test('a repeater too old for region lists', () async {
      repeater.tooOld = true;
      await c.load();
      expect(c.status, RepeaterRegionsStatus.tooOld);
    });

    test('a repeater with no region command at all', () async {
      final old = RepeaterRegionsController((_) async => 'Unknown command');
      await old.load();
      expect(old.status, RepeaterRegionsStatus.tooOld);
    });

    test('a list starting with a name that starts like a refusal', () async {
      repeater
        ..noRegionRepeats = false
        ..regions.insertAll(0, [
          _Region('errigal', null),
          _Region('unknownia', null),
        ]);
      await c.load();
      expect(c.status, RepeaterRegionsStatus.ready);
      expect(_names(c), containsAll(['errigal', 'unknownia']));
    });

    test('no answer', () async {
      repeater.silent = true;
      await c.load();
      expect(c.status, RepeaterRegionsStatus.noAnswer);
    });

    test('a switch sends allowf or denyf, then saves', () async {
      await c.load();
      repeater.sent.clear();
      expect(await c.setRepeats('sf', true), isTrue);
      expect(repeater.sent, ['region allowf sf', 'region save']);
      expect(_region(c, 'sf').repeats, isTrue);
      expect(await c.setRepeats(null, false), isTrue);
      expect(repeater.noRegionRepeats, isFalse);
      expect(c.regions.noRegionRepeats, isFalse);
    });

    test('several regions added at the top, saved once', () async {
      await c.load();
      repeater.sent.clear();
      expect(await c.add(['marin', '#oakland']), isTrue);
      expect(repeater.sent,
          ['region put marin', 'region put oakland', 'region save', 'region'],
          reason: 'its own region is not read again');
      expect(_region(c, 'marin').parent, isNull);
      expect(_region(c, 'oakland').repeats, isTrue);
    });

    test('before repeater 1.15 an added region is then set repeating',
        () async {
      repeater.oldPut = true;
      await c.load();
      repeater.sent.clear();
      expect(await c.add(['marin']), isTrue);
      expect(repeater.sent, [
        'region put marin',
        'region allowf marin',
        'region save',
        'region',
      ]);
      expect(_region(c, 'marin').repeats, isTrue);
    });

    test('a remove the repeater already did counts as done', () async {
      await c.load();
      repeater.regions.removeWhere((r) => r.name == 'la');
      repeater.sent.clear();
      expect(await c.remove('la'), isTrue,
          reason: 'its first reply was lost; the retry finds nothing');
      expect(c.problem, isNull);
      expect(repeater.sent.take(2), ['region remove la', 'region save']);
    });

    test('removing a region first moves the ones under it to the top',
        () async {
      await c.load();
      repeater.sent.clear();
      expect(await c.remove('bayarea'), isTrue);
      expect(repeater.sent.take(4), [
        'region put sf',
        'region denyf sf', // moving turned it on; it was off
        'region remove bayarea',
        'region save',
      ]);
      expect(_names(c), isNot(contains('bayarea')));
      expect(_region(c, 'sf').parent, isNull);
      expect(_region(c, 'sf').repeats, isFalse);
    });

    test('one under it the app never saw: the refusal says so, the rest saved',
        () async {
      await c.load();
      repeater.regions.add(_Region('oakland', 'bayarea'));
      repeater.sent.clear();
      expect(await c.remove('bayarea'), isFalse);
      expect(c.problem, RepeaterRegionsProblem.hasChildren);
      expect(repeater.sent, contains('region save'));
      expect(_names(c), contains('bayarea'));
    });

    test('a refusal partway still saves what went through', () async {
      await c.load();
      repeater.sent.clear();
      expect(await c.add(['marin', 'full', 'oakland']), isFalse);
      expect(c.problem, RepeaterRegionsProblem.refused);
      expect(c.refusal, 'Err - unable to put');
      expect(repeater.sent.take(3),
          ['region put marin', 'region put full', 'region save']);
      expect(_names(c), contains('marin'));
      expect(_names(c), isNot(contains('oakland')));
    });

    test('nothing went through: nothing to save', () async {
      await c.load();
      repeater.sent.clear();
      expect(await c.add(['full']), isFalse);
      expect(c.refusal, 'Err - unable to put');
      expect(repeater.sent, isNot(contains('region save')));
    });

    test('its own region is set without a separate save', () async {
      await c.load();
      repeater.sent.clear();
      expect(await c.setOwnRegion('la'), isTrue);
      expect(repeater.sent, ['region default la', 'region'],
          reason: 'the reply names it: no save, no second read');
      expect(c.ownRegion, 'la');
      expect(await c.setOwnRegion(null), isTrue);
      expect(c.ownRegion, isNull);
    });
  });

  group('the screen', () {
    late _FakeRepeater repeater;
    late RepeaterRegionsController c;
    final contact = Contact(
      publicKey: Uint8List.fromList(List.generate(32, (i) => i)),
      name: 'Hilltop',
      type: advTypeRepeater,
      pathLength: 0,
      path: Uint8List(0),
      pathHashSize: 1,
      lastSeen: DateTime.now(),
    );

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepeaterRegionsScreen(repeater: contact, controller: c),
        ),
      );
      await tester.pumpAndSettle();
    }

    setUp(() {
      repeater = _FakeRepeater()
        ..regions.addAll([
          _Region('bayarea', null),
          _Region('sf', 'bayarea', repeats: false),
        ]);
      c = RepeaterRegionsController(repeater.call);
    });

    testWidgets('what it carries now goes to Nearby Repeaters', (tester) async {
      SharedPreferences.setMockInitialValues({});
      PrefsManager.reset();
      await PrefsManager.initialize();
      final nearby = RegionService();
      await tester.pumpWidget(
        ChangeNotifierProvider<RegionService>.value(
          value: nearby,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RepeaterRegionsScreen(repeater: contact, controller: c),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(nearby.reportOf(contact.publicKeyHex)!.names, ['*', 'bayarea']);

      await c.remove('bayarea');
      await tester.pumpAndSettle();
      expect(nearby.reportOf(contact.publicKeyHex)!.names, ['*']);
    });

    testWidgets('lists the regions flat, by name', (tester) async {
      await open(tester);
      expect(find.text('Hilltop'), findsOneWidget);
      expect(find.text('Repeat messages with no region'), findsOneWidget);
      expect(find.text('bayarea'), findsOneWidget);
      expect(find.text('Not repeated'), findsOneWidget);
      double indent(String name) => tester.getTopLeft(find.text(name)).dx;

      expect(indent('sf'), indent('bayarea'));
      expect(find.text('Move under…'), findsNothing);
    });

    testWidgets('turning off messages with no region asks first',
        (tester) async {
      await open(tester);
      await tester.tap(find.widgetWithText(
          SwitchListTile, 'Repeat messages with no region'));
      await tester.pumpAndSettle();
      expect(find.text('Stop repeating messages with no region?'),
          findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repeater.noRegionRepeats, isTrue);

      await tester.tap(find.widgetWithText(
          SwitchListTile, 'Repeat messages with no region'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn off'));
      await tester.pumpAndSettle();
      expect(repeater.noRegionRepeats, isFalse);
    });

    testWidgets('add a region from the dialog', (tester) async {
      await open(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bayarea');
      await tester.pump();
      expect(find.text('Already on this repeater.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'marin');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect(repeater.regions.map((r) => r.name), contains('marin'));
      expect(find.text('marin'), findsOneWidget);
    });

    // Review, 2026-12-22: the row showed '…' for good and did nothing.
    testWidgets("its own region not answering says so, and a tap asks again",
        (tester) async {
      repeater
        ..own = 'bayarea'
        ..silentDefault = true;
      await open(tester);
      expect(find.text("The repeater didn't answer. Try again."), findsOneWidget);

      repeater.silentDefault = false;
      await tester.tap(find.text("Repeater's own region"));
      await tester.pumpAndSettle();
      expect(find.text("The repeater didn't answer. Try again."), findsNothing);
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, "Repeater's own region"),
          matching: find.text('bayarea'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a repeater too old says so', (tester) async {
      repeater.tooOld = true;
      await open(tester);
      expect(find.textContaining('1.15 or newer'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
    });
  });
}
