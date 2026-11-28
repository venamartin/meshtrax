import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/radio_settings.dart';
import 'package:meshtrax/models/trax_repeater.dart';
import 'package:meshtrax/services/storage_service.dart';
import 'package:meshtrax/services/trax_repeaters.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'trax_repeater_fakes.dart';

// Repeaters go along with TRAX mode on a loan (tempradio): their firmware
// puts them back on their own settings when it runs out, so every packet
// may be lost and they still come home. This phone pulls the farthest
// first, follows TRAX's end, shortens the loan to a minute on Leave and
// checks for each one at home.
class _Radio extends MeshCoreConnector {
  List<Contact> contactList = [];
  bool connected = true;

  @override
  bool get isConnected => connected;
  @override
  List<Contact> get contacts => contactList;
  @override
  String get selfPublicKeyHex => 'aa' * 32;

  void tune(LoRaParams p) => noteRadioSettingsSaved(
    freqKhz: p.freqKhz,
    bwHz: p.bwHz,
    sf: p.sf,
    cr: p.cr,
    txPower: 20,
  );

  LoRaParams? get params =>
      switch ((currentFreqHz, currentBwHz, currentSf, currentCr)) {
        (final f?, final b?, final s?, final c?) => LoRaParams(
          freqKhz: f,
          bwHz: b,
          sf: s,
          cr: c,
        ),
        _ => null,
      };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final t0 = DateTime(2026, 11, 28, 9);
  late _Radio radio;
  late FakeRepeaterLink link;
  late TraxRepeaters keeper;
  late List<TraxLoan> notified;
  DateTime? end;

  // Near: one hop. Far: three, through Near.
  final near = repeaterContact(0x31, 'Near', pathLength: 1);
  final far = repeaterContact(0x32, 'Far', pathLength: 3);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    radio = _Radio()..contactList = [near, far];
    notified = [];
    end = null;
  });

  /// The keeper on fake time from [t0], both repeaters taken.
  void begin(FakeAsync async, {bool takeBoth = true}) {
    // On fake time: the connector's change notices run on a timer.
    radio.tune(home910);
    DateTime clock() => t0.add(async.elapsed);
    link = FakeRepeaterLink(clock, () => radio.params)
      ..add(FakeRepeater(near))
      ..add(FakeRepeater(far));
    keeper = TraxRepeaters(
      radio,
      link: link,
      clock: clock,
      onNotHeardHome: (l) async => notified.add(l),
    )..tripEnd = () => end;
    if (takeBoth) {
      keeper.take(near, 'pw');
      keeper.take(far, 'pw');
      async.elapse(const Duration(minutes: 1));
    }
    link.log.clear();
  }

  FakeRepeater rep(Contact c) => link.repeaters[c.publicKeyHex]!;
  TraxLoan loan(Contact c) => keeper.loanFor(c.publicKeyHex)!;
  DateTime now(FakeAsync async) => t0.add(async.elapsed);

  /// TRAX start as TraxService runs it: pull, switch, check.
  void startTrax(FakeAsync async, Duration left) {
    end = now(async).add(left);
    keeper.pull(trax: trax918, until: end!);
    async.elapse(const Duration(minutes: 3));
    radio.tune(trax918);
    keeper.checkOnTrax();
    async.elapse(const Duration(minutes: 1));
  }

  test('take: firmware 1.7.4 or later, its own settings read, its password '
      'kept on this phone', () {
    fakeAsync((async) {
      begin(async, takeBoth: false);
      link.add(FakeRepeater(near, firmware: 'v1.7.3 (Build: 1 Jul 2025)'));
      TraxTakeOutcome? out;
      keeper.take(near, 'pw').then((o) => out = o);
      async.elapse(const Duration(seconds: 10));
      expect(out, TraxTakeOutcome.oldFirmware);
      expect(keeper.taken, isEmpty);

      link.add(FakeRepeater(near, firmware: 'v1.7.4 (Build: 23 Jul 2025)'));
      keeper.take(near, 'secret').then((o) => out = o);
      async.elapse(const Duration(seconds: 10));
      expect(out, TraxTakeOutcome.ok);
      final taken = keeper.taken.single;
      expect(taken.home, home910);
      expect(taken.firmware, 'v1.7.4');
      String? saved;
      StorageService()
          .getRepeaterPassword(near.publicKeyHex)
          .then((p) => saved = p);
      async.flushMicrotasks();
      expect(saved, 'secret');
    });
  });

  test('pull: the farthest first, each on a loan to the end + 2 h; heard on '
      'TRAX after this radio switches', () {
    fakeAsync((async) {
      begin(async);
      startTrax(async, const Duration(days: 2));
      expect(link.log.take(4), [
        'login Far',
        'Far: tempradio 918.000,62.5,7,5,3000',
        'login Near',
        'Near: tempradio 918.000,62.5,7,5,3000',
      ]);
      expect(link.log.skip(4), ['login Far flood', 'login Near flood']);
      for (final c in [near, far]) {
        expect(loan(c).state, TraxLoanState.withGroup);
        expect(rep(c).at(now(async)), trax918);
        final until = loan(c).until!;
        expect(
          until.difference(end!.add(const Duration(hours: 2))).inSeconds.abs(),
          lessThan(60),
        );
      }
    });
  });

  test('an OK lost at home: heard on TRAX anyway, and its end confirmed '
      'there', () {
    fakeAsync((async) {
      begin(async);
      rep(far).loseReplies = 4;
      end = now(async).add(const Duration(days: 1));
      keeper.pull(trax: trax918, until: end!);
      async.elapse(const Duration(minutes: 3));
      expect(loan(far).state, TraxLoanState.moving);
      expect(loan(far).until, isNull, reason: 'no OK');
      expect(loan(far).latest, isNotNull);

      radio.tune(trax918);
      keeper.checkOnTrax();
      async.elapse(const Duration(minutes: 1));
      expect(loan(far).state, TraxLoanState.withGroup);
      expect(loan(far).until, isNotNull, reason: 'renewed on TRAX');
      expect(
        link.log.last,
        matches(RegExp(r'^Far: tempradio 918\.000,62\.5,7,5,15\d\d flood$')),
      );
    });
  });

  test('one not reached stays home and TRAX goes on; no password, the '
      'same', () {
    fakeAsync((async) {
      begin(async);
      rep(far).off = true;
      StorageService().removeRepeaterPassword(near.publicKeyHex);
      async.flushMicrotasks();
      var done = false;
      keeper
          .pull(trax: trax918, until: now(async).add(const Duration(hours: 5)))
          .then((_) => done = true);
      async.elapse(const Duration(minutes: 1));
      expect(done, isTrue);
      expect(loan(far).state, TraxLoanState.stayedHome);
      expect(loan(far).why, TraxStayedWhy.noAnswer);
      expect(loan(near).why, TraxStayedWhy.noPassword);
      expect(rep(near).commands, isNot(contains(startsWith('tempradio'))));
    });
  });

  test('Go without it: the one being pulled stays home at once, the next '
      'goes on', () {
    fakeAsync((async) {
      begin(async);
      rep(far).off = true;
      link.perTry = const Duration(seconds: 20);
      keeper.pull(
        trax: trax918,
        until: now(async).add(const Duration(hours: 5)),
      );
      async.elapse(const Duration(seconds: 5));
      expect(keeper.work?.name, 'Far');
      expect(keeper.canSkip, isTrue);
      keeper.skip();
      async.flushMicrotasks();
      expect(loan(far).state, TraxLoanState.stayedHome);
      expect(loan(far).why, TraxStayedWhy.skipped);
      async.elapse(const Duration(minutes: 2));
      expect(loan(near).state, TraxLoanState.moving);
      expect(loan(near).until, isNotNull);
      expect(
        link.log.where((l) => l == 'login Far'),
        hasLength(1),
        reason: 'no more tries after the skip',
      );
    });
  });

  test('the end moves: each loan follows; one that missed it goes again '
      '10 minutes later', () {
    fakeAsync((async) {
      begin(async);
      startTrax(async, const Duration(hours: 10));
      link.log.clear();
      rep(near).loseRequests = TraxRepeaters.traxCommandAttempts;
      end = end!.add(const Duration(hours: 3));
      keeper.followEnd();
      async.elapse(const Duration(minutes: 1));
      final wanted = end!.add(const Duration(hours: 2));
      expect(loan(far).until!.difference(wanted).inSeconds.abs(), lessThan(60));
      expect(loan(near).until!.isBefore(wanted), isTrue, reason: 'missed');
      expect(
        loan(near).latest!.difference(wanted).inSeconds.abs(),
        lessThan(60),
      );

      async.elapse(const Duration(minutes: 10));
      expect(
        loan(near).until!.difference(wanted).inSeconds.abs(),
        lessThan(60),
      );
      expect(rep(near).at(now(async)), trax918);
    });
  });

  test('a week at most, renewed a day before it runs out', () {
    fakeAsync((async) {
      begin(async);
      startTrax(async, const Duration(days: 10));
      expect(link.log[1], 'Far: tempradio 918.000,62.5,7,5,10080');
      link.log.clear();
      async.elapse(const Duration(days: 5, hours: 23));
      expect(link.log, isEmpty);
      // A day before the week runs out the end is within reach: the
      // renewal goes to it, 4 days and 2 hours on.
      async.elapse(const Duration(hours: 1));
      expect(link.log, contains('Far: tempradio 918.000,62.5,7,5,5880 flood'));
      async.elapse(const Duration(days: 3));
      expect(rep(far).at(now(async)), trax918, reason: 'still away');
      async.elapse(const Duration(days: 1, hours: 3));
      expect(rep(far).at(now(async)), home910, reason: 'home after the end');
    });
  });

  test('Leave: a minute left on each loan, the farthest first; heard at '
      'home after it', () {
    fakeAsync((async) {
      begin(async);
      startTrax(async, const Duration(hours: 6));
      link.log.clear();
      keeper.sendHome();
      async.elapse(const Duration(seconds: 10));
      expect(link.log, [
        'Far: tempradio 918.000,62.5,7,5,1 flood',
        'Near: tempradio 918.000,62.5,7,5,1 flood',
      ]);
      expect(loan(far).state, TraxLoanState.goingHome);
      radio.tune(home910);

      async.elapse(const Duration(minutes: 2));
      for (final c in [near, far]) {
        expect(rep(c).at(now(async)), home910);
        expect(loan(c).state, TraxLoanState.home);
      }
      expect(keeper.homeward, isEmpty);
      expect(notified, isEmpty);
    });
  });

  test('Leave unanswered: it returns by itself when its loan runs out, and '
      'is checked for then', () {
    fakeAsync((async) {
      begin(async);
      startTrax(async, const Duration(hours: 1));
      final latest = loan(far).latest!;
      rep(far).loseRequests = TraxRepeaters.traxCommandAttempts;
      keeper.sendHome();
      async.elapse(const Duration(seconds: 30));
      expect(loan(far).state, TraxLoanState.returnsByItself);
      expect(loan(far).latest, latest);
      radio.tune(home910);

      async.elapse(const Duration(minutes: 5));
      expect(rep(far).at(now(async)), trax918, reason: 'its loan runs on');
      expect(loan(far).state, TraxLoanState.returnsByItself);
      expect(loan(near).state, TraxLoanState.home);

      async.elapse(latest.difference(now(async)) + const Duration(minutes: 1));
      expect(rep(far).at(now(async)), home910);
      expect(loan(far).state, TraxLoanState.home);
      expect(notified, isEmpty);
    });
  });

  test('not heard at home after its loan: one notification, and Check '
      'again says no more', () {
    fakeAsync((async) {
      begin(async);
      startTrax(async, const Duration(hours: 1));
      keeper.sendHome();
      async.elapse(const Duration(seconds: 30));
      radio.tune(home910);
      rep(far).off = true;

      async.elapse(const Duration(minutes: 10));
      expect(loan(far).state, TraxLoanState.notHeardHome);
      expect(notified.single.key, far.publicKeyHex);

      keeper.checkHome(far.publicKeyHex);
      async.elapse(const Duration(minutes: 1));
      expect(notified, hasLength(1));

      rep(far).off = false;
      keeper.checkHome(far.publicKeyHex);
      async.elapse(const Duration(minutes: 1));
      expect(loan(far).state, TraxLoanState.home);
      expect(keeper.homeward, isEmpty);
    });
  });

  test('a restart carries on: the home check after Leave runs at the next '
      'connect', () {
    fakeAsync((async) {
      begin(async);
      startTrax(async, const Duration(hours: 1));
      keeper.sendHome();
      async.elapse(const Duration(seconds: 30));
      keeper.dispose();

      radio.tune(home910);
      DateTime clock() => t0.add(async.elapsed);
      final again = TraxRepeaters(radio, link: link, clock: clock);
      expect(again.homeward.map((l) => l.name), ['Far', 'Near']);
      // Checked at once: still on TRAX for their last minute, so again
      // half a minute after it.
      async.elapse(const Duration(minutes: 2));
      expect(again.homeward, isEmpty);
      again.dispose();
    });
  });

  test('left elsewhere: every loan runs out by itself', () {
    fakeAsync((async) {
      begin(async);
      startTrax(async, const Duration(hours: 1));
      radio.tune(home910);
      keeper.leftElsewhere(radio.selfPublicKeyHex);
      async.elapse(const Duration(minutes: 2));
      expect(loan(far).state, TraxLoanState.returnsByItself);
      async.elapse(const Duration(hours: 3, minutes: 10));
      expect(loan(far).state, TraxLoanState.home);
    });
  });

  test('Pull now: one left at home, by the deadline', () {
    fakeAsync((async) {
      begin(async);
      rep(near).off = true;
      startTrax(async, const Duration(hours: 4));
      expect(loan(near).state, TraxLoanState.stayedHome);

      rep(near).off = false;
      radio.tune(home910);
      keeper.pullNow(
        near.publicKeyHex,
        trax: trax918,
        until: end!,
        deadline: now(async).add(const Duration(seconds: 52)),
      );
      async.elapse(const Duration(seconds: 10));
      radio.tune(trax918);
      keeper.checkOnTrax(only: near.publicKeyHex);
      async.elapse(const Duration(seconds: 10));
      expect(loan(near).state, TraxLoanState.withGroup);
    });
  });

  test('Pull now stops at its deadline', () {
    fakeAsync((async) {
      begin(async);
      rep(near).off = true;
      startTrax(async, const Duration(hours: 4));
      radio.tune(home910);
      link.perTry = const Duration(seconds: 30);
      var done = false;
      keeper
          .pullNow(
            near.publicKeyHex,
            trax: trax918,
            until: end!,
            deadline: now(async).add(const Duration(seconds: 52)),
          )
          .then((_) => done = true);
      async.elapse(const Duration(seconds: 52));
      async.flushMicrotasks();
      expect(done, isTrue);
      expect(loan(near).state, TraxLoanState.stayedHome);
    });
  });

  group('repeater CLI', () {
    test(
      'tempradio, its OK, ver and get radio as the firmware writes them',
      () {
        expect(
          TraxRepeaterCli.tempRadio(trax918, 1440),
          'tempradio 918.000,62.5,7,5,1440',
        );
        expect(TraxRepeaterCli.isOk('OK - temp params for 1440 mins'), isTrue);
        expect(TraxRepeaterCli.isOk('Error, invalid params'), isFalse);
        expect(TraxRepeaterCli.version('v1.18.0 (Build: 15 Oct 2026)'), (
          1,
          18,
          0,
        ));
        expect(TraxRepeaterCli.hasTempRadio((1, 7, 4)), isTrue);
        expect(TraxRepeaterCli.hasTempRadio((1, 7, 3)), isFalse);
        expect(TraxRepeaterCli.hasTempRadio((2, 0, 0)), isTrue);
        expect(TraxRepeaterCli.radio('> 910.5250244,62.5,7,5'), home910);
        expect(TraxRepeaterCli.radio('910.5250244,62.500,7,5'), home910);
        expect(TraxRepeaterCli.radio('Unknown command'), isNull);
      },
    );

    test('a loan survives the trip to storage and back', () {
      final l = TraxLoan(
        key: far.publicKeyHex,
        name: 'Far',
        radioKey: 'aa',
        trax: trax918,
        home: home910,
        state: TraxLoanState.returnsByItself,
        why: TraxStayedWhy.skipped,
        until: t0,
        latest: t0.add(const Duration(hours: 1)),
        homeChecks: 1,
        notified: true,
      );
      final back = TraxLoan.fromJson(l.toJson())!;
      expect(back.toJson(), l.toJson());
    });
  });

  test('unawaited futures leave nothing running', () {
    fakeAsync((async) {
      begin(async);
      unawaited(keeper.dismiss());
      async.flushMicrotasks();
      keeper.dispose();
      expect(async.pendingTimers, isEmpty);
    });
  });
}
