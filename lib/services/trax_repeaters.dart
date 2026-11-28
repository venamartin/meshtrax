import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../models/contact.dart';
import '../models/radio_settings.dart';
import '../models/trax_repeater.dart';
import '../storage/prefs_manager.dart';
import '../utils/app_logger.dart';
import 'notification_service.dart';
import 'repeater_command_service.dart';
import 'server_login_service.dart';
import 'storage_service.dart';

/// How the keeper reaches a repeater: a login and a CLI command, each with
/// its own tries, which stop at the next try once [stop] says so. Null when
/// nothing answered.
abstract class TraxRepeaterLink {
  /// True: logged in as admin. False: refused, or not admin.
  Future<bool?> login(
    Contact repeater,
    String password, {
    required bool flood,
    required int attempts,
    void Function(int attempt)? onAttempt,
    bool Function()? stop,
  });

  Future<String?> command(
    Contact repeater,
    String command, {
    required bool flood,
    required int attempts,
    void Function(int attempt)? onAttempt,
    bool Function()? stop,
  });

  void dispose();
}

/// What the keeper is doing, for the sheet.
enum TraxRepeaterTask { reading, pulling, checking, renewing, sendingHome }

typedef TraxRepeaterWork = ({
  String key,
  String name,
  TraxRepeaterTask task,
  int attempt,
});

enum TraxTakeOutcome { ok, noAnswer, oldFirmware, unreadable }

/// Repeaters that go along with TRAX mode. Each phone pulls the repeaters
/// it is admin of and took ("Take on TRAX"). A repeater moves on a loan
/// (tempradio), never with `set radio`: its firmware puts it back on its
/// own settings when the loan runs out, even with every packet and phone
/// lost, and a reboot does too. Leave shortens the loan to a minute, and
/// a check at home after it says when each one is back.
class TraxRepeaters extends ChangeNotifier {
  TraxRepeaters(
    this._connector, {
    TraxRepeaterLink? link,
    StorageService? storage,
    DateTime Function()? clock,
    Future<void> Function(TraxLoan loan)? onNotHeardHome,
  }) : _link = link ?? MeshCoreTraxRepeaterLink(_connector),
       _storage = storage ?? StorageService(),
       _clock = clock ?? DateTime.now,
       _onNotHeardHome = onNotHeardHome ?? _notify {
    _taken = _loadTaken();
    _loans = _loadLoans();
    _connector.addListener(_onConnector);
    _onConnector();
  }

  final MeshCoreConnector _connector;
  final TraxRepeaterLink _link;
  final StorageService _storage;
  final DateTime Function() _clock;
  final Future<void> Function(TraxLoan loan) _onNotHeardHome;

  /// TRAX mode's end while it is on (set by TraxService).
  DateTime? Function()? tripEnd;

  static const _takenKey = 'trax_repeaters';
  static const _loansKey = 'trax_repeater_loans';

  /// Tries at home, where the mesh may be busy: the radio's route first,
  /// then floods.
  static const homeLoginAttempts = 3;
  static const homeCommandAttempts = 4;

  /// Tries on TRAX, where every radio repeats: floods.
  static const traxLoginAttempts = 3;
  static const traxCommandAttempts = 4;

  /// After Leave, the first home check: the minute's loan and its switch.
  static const firstHomeCheck = Duration(seconds: 75);

  /// After a loan's end, a check that missed it waits this long, and this
  /// many misses make it not heard at home.
  static const homeCheckGap = Duration(minutes: 5);
  static const homeCheckMisses = 2;

  /// A repeater not heard on TRAX gets one more check this much later.
  static const recheckAfter = Duration(minutes: 2);

  /// A loan change it didn't answer goes again this much later.
  static const retryAfter = Duration(minutes: 10);

  /// A week-long loan is renewed with less than this left.
  static const renewWithin = Duration(days: 1);

  late List<TraxTakenRepeater> _taken;
  late List<TraxLoan> _loans;
  TraxRepeaterWork? _work;
  final _retryAt = <String, DateTime>{};
  final _recheckAt = <String, DateTime>{};
  Future<void> _queue = Future<void>.value();
  int _running = 0;
  Completer<void>? _skip;
  Timer? _timer;

  /// The latest loan sent: a repeater moves 2 s after it.
  DateTime? _lastMoveAt;

  List<TraxTakenRepeater> get taken => List.unmodifiable(_taken);
  List<TraxLoan> get loans => List.unmodifiable(_loans);
  TraxRepeaterWork? get work => _work;

  bool isTaken(String key) => _taken.any((t) => t.key == key);
  TraxLoan? loanFor(String key) =>
      _loans.where((l) => l.key == key).firstOrNull;

  /// Repeaters back from TRAX mode but not yet heard at home.
  List<TraxLoan> get homeward => [
    for (final l in _loans)
      if (l.homeward) l,
  ];

  /// "Go without it" fits: a repeater is being pulled or sent home.
  bool get canSkip => switch (_work?.task) {
    TraxRepeaterTask.pulling ||
    TraxRepeaterTask.sendingHome => !(_skip?.isCompleted ?? true),
    _ => false,
  };

  /// Its own settings, for a Pull now: as it last gave them.
  LoRaParams? homeOf(String key) =>
      loanFor(key)?.home ?? _taken.where((t) => t.key == key).firstOrNull?.home;

  /// Reads the firmware and the radio settings of [repeater], just logged
  /// in as admin with [password], and takes it along from now on. Its
  /// password stays on this phone for the logins TRAX mode makes.
  Future<TraxTakeOutcome> take(Contact repeater, String password) =>
      _serial(() async {
        final key = repeater.publicKeyHex;
        void at(int a) => _setWork(repeater, TraxRepeaterTask.reading, a);
        final ver = await _link.command(
          repeater,
          'ver',
          flood: false,
          attempts: homeCommandAttempts,
          onAttempt: at,
        );
        if (ver == null) return TraxTakeOutcome.noAnswer;
        final version = TraxRepeaterCli.version(ver);
        if (version == null || !TraxRepeaterCli.hasTempRadio(version)) {
          return TraxTakeOutcome.oldFirmware;
        }
        final radio = await _link.command(
          repeater,
          'get radio',
          flood: false,
          attempts: homeCommandAttempts,
          onAttempt: at,
        );
        if (radio == null) return TraxTakeOutcome.noAnswer;
        final home = TraxRepeaterCli.radio(radio);
        if (home == null) return TraxTakeOutcome.unreadable;
        await _storage.saveRepeaterPassword(key, password);
        final (a, b, c) = version;
        _taken = [
          for (final t in _taken)
            if (t.key != key) t,
          TraxTakenRepeater(
            key: key,
            name: repeater.name,
            home: home,
            firmware: 'v$a.$b.$c',
          ),
        ];
        await _saveTaken();
        appLogger.info(
          'Takes ${repeater.name} on TRAX: home ${home.wireText}, v$a.$b.$c',
          tag: 'TraxRepeaters',
        );
        return TraxTakeOutcome.ok;
      });

  Future<void> drop(String key) async {
    _taken = [
      for (final t in _taken)
        if (t.key != key) t,
    ];
    await _saveTaken();
    notifyListeners();
  }

  /// Before this radio moves to [trax]: each repeater taken along goes on
  /// a loan to [until] + 2 h, the farthest first, so a nearer one isn't
  /// gone from the path to it. One that can't be reached stays home.
  Future<void> pull({required LoRaParams trax, required DateTime until}) =>
      _serial(() async {
        final radioKey = _connector.selfPublicKeyHex;
        final taken = {for (final t in _taken) t.key};
        _loans.removeWhere((l) => taken.contains(l.key));
        for (final t in _order(_taken, (t) => t.key)) {
          final loan = TraxLoan(
            key: t.key,
            name: t.name,
            radioKey: radioKey,
            trax: trax,
            home: t.home,
            state: TraxLoanState.moving,
          );
          await _pullOne(loan, until: until);
        }
      });

  /// Pull now: one repeater, by [deadline], while this radio is back at
  /// its home for a moment.
  Future<void> pullNow(
    String key, {
    required LoRaParams trax,
    required DateTime until,
    required DateTime deadline,
  }) => _serial(() async {
    final before = loanFor(key);
    final t = _taken.where((t) => t.key == key).firstOrNull;
    final home = before?.home ?? t?.home;
    if (home == null) return;
    final loan = TraxLoan(
      key: key,
      name: before?.name ?? t!.name,
      radioKey: _connector.selfPublicKeyHex,
      trax: trax,
      home: home,
      state: TraxLoanState.moving,
      latest: before?.latest,
    );
    await _pullOne(loan, until: until, deadline: deadline, before: before);
  });

  Future<void> _pullOne(
    TraxLoan loan, {
    required DateTime until,
    DateTime? deadline,
    TraxLoan? before,
  }) async {
    final contact = _contact(loan.key);
    if (contact == null) {
      await _put(_stayed(loan, TraxStayedWhy.notInContacts, before));
      return;
    }
    final password = await _storage.getRepeaterPassword(loan.key);
    if (password == null) {
      await _put(_stayed(loan, TraxStayedWhy.noPassword, before));
      return;
    }
    await _put(loan);
    final skip = _skip = Completer<void>();
    bool stop() =>
        skip.isCompleted || (deadline != null && !_clock().isBefore(deadline));
    final hop = deadline != null;
    final login = await _race(
      _link.login(
        contact,
        password,
        flood: false,
        attempts: hop ? 2 : homeLoginAttempts,
        onAttempt: (a) => _setWork(contact, TraxRepeaterTask.pulling, a),
        stop: stop,
      ),
      deadline: deadline,
    );
    if (login != true) {
      final why = stop()
          ? TraxStayedWhy.skipped
          : login == null
          ? TraxStayedWhy.noAnswer
          : TraxStayedWhy.refused;
      await _put(_stayed(loan, why, before));
      return;
    }
    final now = _clock();
    final end = _loanEnd(until, now);
    final minutes = _minutes(end, now);
    DateTime? sentAt;
    final reply = await _race(
      _link.command(
        contact,
        TraxRepeaterCli.tempRadio(loan.trax, minutes),
        flood: false,
        attempts: hop ? 2 : homeCommandAttempts,
        onAttempt: (a) {
          sentAt = _lastMoveAt = _clock();
          _setWork(contact, TraxRepeaterTask.pulling, a);
        },
        stop: stop,
      ),
      deadline: deadline,
    );
    final ends = sentAt?.add(
      Duration(minutes: minutes) + TraxRepeaterCli.switchDelay,
    );
    if (reply != null && TraxRepeaterCli.isOk(reply)) {
      appLogger.info(
        '${loan.name} on loan to ${loan.trax.wireText} for $minutes min',
        tag: 'TraxRepeaters',
      );
      await _put(loan.copyWith(until: () => ends, latest: () => ends));
    } else if (reply != null) {
      appLogger.warn(
        '${loan.name} refused the loan: $reply',
        tag: 'TraxRepeaters',
      );
      await _put(_stayed(loan, TraxStayedWhy.refused, before));
    } else if (ends == null) {
      await _put(_stayed(loan, TraxStayedWhy.skipped, before));
    } else {
      // No answer, yet the loan may have landed with its OK lost: the
      // check on TRAX tells.
      appLogger.warn(
        '${loan.name} did not answer the loan; checking on TRAX',
        tag: 'TraxRepeaters',
      );
      await _put(loan.copyWith(latest: () => _later(loan.latest, ends)));
    }
  }

  /// One that stayed home, unless it was already away: a failed Pull now
  /// leaves a repeater not heard on TRAX as it was.
  TraxLoan _stayed(TraxLoan loan, TraxStayedWhy why, TraxLoan? before) =>
      before != null && before.away
      ? before
      : loan.copyWith(state: TraxLoanState.stayedHome, why: () => why);

  /// With this radio on TRAX: who is heard there. Logs in by flood, which
  /// every radio on TRAX relays.
  Future<void> checkOnTrax({String? only}) => _serial(() async {
    final radioKey = _connector.selfPublicKeyHex;
    final asked = [
      for (final l in _loans)
        if (l.radioKey == radioKey &&
            (only == null || l.key == only) &&
            (l.state == TraxLoanState.moving ||
                l.state == TraxLoanState.notHeard))
          l,
    ];
    // The last one asked moves 2 s after its loan: not listened for sooner.
    if (_lastMoveAt case final at? when asked.isNotEmpty) {
      final wait = at
          .add(TraxRepeaterCli.switchDelay + const Duration(seconds: 1))
          .difference(_clock());
      if (wait > Duration.zero) await Future<void>.delayed(wait);
    }
    for (final loan in asked) {
      final contact = _contact(loan.key);
      final password = await _storage.getRepeaterPassword(loan.key);
      final heard = contact == null || password == null
          ? null
          : await _link.login(
              contact,
              password,
              flood: true,
              attempts: traxLoginAttempts,
              onAttempt: (a) => _setWork(contact, TraxRepeaterTask.checking, a),
            );
      final now = _clock();
      if (heard == null) {
        // Asked twice and not heard: it waits for a tap.
        if (loan.state == TraxLoanState.moving) {
          _recheckAt[loan.key] = now.add(recheckAfter);
        } else {
          _recheckAt.remove(loan.key);
        }
        await _put(loan.copyWith(state: TraxLoanState.notHeard));
      } else {
        _recheckAt.remove(loan.key);
        await _put(loan.copyWith(state: TraxLoanState.withGroup, heardAt: now));
      }
    }
    await _renewDue();
  });

  /// TRAX mode's end moved: each loan follows it.
  Future<void> followEnd() => _serial(() async {
    _retryAt.clear();
    await _renewDue();
  });

  Future<void> _renewDue() async {
    final end = tripEnd?.call();
    if (end == null) return;
    final radioKey = _connector.selfPublicKeyHex;
    final phone = _phone();
    for (final loan in [..._loans]) {
      final now = _clock();
      if (loan.radioKey != radioKey ||
          loan.state != TraxLoanState.withGroup ||
          loan.trax != phone ||
          !_needsRenewal(loan, end, now) ||
          (_retryAt[loan.key]?.isAfter(now) ?? false)) {
        continue;
      }
      final contact = _contact(loan.key);
      if (contact == null) {
        _retryAt[loan.key] = now.add(retryAfter);
        continue;
      }
      final minutes = _minutes(_loanEnd(end, now), now);
      DateTime? sentAt;
      final reply = await _link.command(
        contact,
        TraxRepeaterCli.tempRadio(loan.trax, minutes),
        flood: true,
        attempts: traxCommandAttempts,
        onAttempt: (a) {
          sentAt = _clock();
          _setWork(contact, TraxRepeaterTask.renewing, a);
        },
      );
      final ends = sentAt?.add(
        Duration(minutes: minutes) + TraxRepeaterCli.switchDelay,
      );
      if (reply != null && TraxRepeaterCli.isOk(reply)) {
        _retryAt.remove(loan.key);
        await _put(loan.copyWith(until: () => ends, latest: () => ends));
      } else {
        _retryAt[loan.key] = _clock().add(retryAfter);
        await _put(loan.copyWith(latest: () => _later(loan.latest, ends)));
      }
    }
  }

  /// A loan to renew: its end unconfirmed or away from TRAX's end + 2 h;
  /// or, past a week's reach, with less than a day left.
  static bool _needsRenewal(TraxLoan loan, DateTime end, DateTime now) {
    final until = loan.until;
    if (until == null) return true;
    final target = end.add(TraxRepeaterCli.afterEnd);
    if (target.isAfter(now.add(TraxRepeaterCli.maxLoan))) {
      return until.difference(now) < renewWithin;
    }
    return until.difference(target).abs() > const Duration(minutes: 2);
  }

  /// Leave, with this radio still on TRAX: each loan shortened to a minute,
  /// the farthest first. A minute, not a move: one that misses the OK is
  /// still on TRAX for the next try, and its firmware puts it back on its
  /// own settings, whatever this phone read of them. One that doesn't
  /// answer returns by itself when its loan runs out.
  Future<void> sendHome() => _serial(() async {
    final radioKey = _connector.selfPublicKeyHex;
    _loans.removeWhere(
      (l) => l.radioKey == radioKey && l.state == TraxLoanState.stayedHome,
    );
    final away = [
      for (final l in _loans)
        if (l.radioKey == radioKey && l.away) l,
    ];
    for (final loan in _order(away, (l) => l.key)) {
      final contact = _contact(loan.key);
      final left = _clock();
      if (contact == null) {
        await _put(_returning(loan, left));
        continue;
      }
      final skip = _skip = Completer<void>();
      DateTime? sentAt;
      final reply = await _race(
        _link.command(
          contact,
          TraxRepeaterCli.tempRadio(loan.trax, 1),
          flood: true,
          attempts: loan.state == TraxLoanState.withGroup
              ? traxCommandAttempts
              : 2,
          onAttempt: (a) {
            sentAt = _clock();
            _setWork(contact, TraxRepeaterTask.sendingHome, a);
          },
          stop: () => skip.isCompleted,
        ),
      );
      if (reply != null && TraxRepeaterCli.isOk(reply) && sentAt != null) {
        final ends = sentAt!.add(
          const Duration(minutes: 1) + TraxRepeaterCli.switchDelay,
        );
        await _put(
          loan.copyWith(
            state: TraxLoanState.goingHome,
            until: () => ends,
            latest: () => ends,
            homeChecks: 0,
          ),
        );
        _checkAt[loan.key] = left.add(firstHomeCheck);
      } else {
        await _put(_returning(loan, left));
      }
    }
    await _saveLoans();
  });

  /// This radio left TRAX mode elsewhere (another phone, the radio
  /// settings): every loan of it runs out by itself.
  Future<void> leftElsewhere(String radioKey) => abandon(radioKey);

  /// This radio didn't move after its repeaters did: they return by
  /// themselves.
  Future<void> abandon(String radioKey) => _serial(() async {
    final now = _clock();
    for (final loan in [..._loans]) {
      if (loan.radioKey != radioKey) continue;
      if (loan.state == TraxLoanState.stayedHome) {
        _loans.remove(loan);
      } else if (loan.away) {
        await _put(_returning(loan, now));
      }
    }
    await _saveLoans();
  });

  TraxLoan _returning(TraxLoan loan, DateTime now) {
    _checkAt[loan.key] = now.add(firstHomeCheck);
    return loan.copyWith(state: TraxLoanState.returnsByItself, homeChecks: 0);
  }

  /// When each homeward repeater is next checked at home.
  final _checkAt = <String, DateTime>{};

  /// "Check again": a homeward repeater checked at home now.
  Future<void> checkHome(String key) => _serial(() async {
    final loan = loanFor(key);
    if (loan == null || !loan.homeward || _phone() != loan.home) return;
    await _homeCheck(loan, tapped: true);
  });

  Future<void> _homeCheck(TraxLoan loan, {bool tapped = false}) async {
    final contact = _contact(loan.key);
    final password = await _storage.getRepeaterPassword(loan.key);
    final heard = contact == null || password == null
        ? null
        : await _link.login(
            contact,
            password,
            flood: false,
            attempts: homeLoginAttempts,
            onAttempt: (a) => _setWork(contact, TraxRepeaterTask.checking, a),
          );
    final now = _clock();
    if (heard != null) {
      _checkAt.remove(loan.key);
      appLogger.info('${loan.name} is home', tag: 'TraxRepeaters');
      await _put(loan.copyWith(state: TraxLoanState.home, heardAt: now));
      return;
    }
    final latest = loan.latest ?? now;
    if (now.isBefore(latest)) {
      _checkAt[loan.key] = latest.add(const Duration(seconds: 30));
      return;
    }
    final misses = loan.homeChecks + 1;
    if (misses < homeCheckMisses && !tapped) {
      _checkAt[loan.key] = now.add(homeCheckGap);
      await _put(loan.copyWith(homeChecks: misses));
      return;
    }
    _checkAt.remove(loan.key);
    final out = loan.copyWith(
      state: TraxLoanState.notHeardHome,
      homeChecks: misses,
      notified: true,
    );
    await _put(out);
    if (!loan.notified) {
      appLogger.warn(
        '${loan.name} not heard at home after its loan',
        tag: 'TraxRepeaters',
      );
      await _onNotHeardHome(out);
    }
  }

  /// Settled ones off the list: home, or no longer looked for.
  Future<void> dismiss() async {
    _loans.removeWhere((l) => !l.away);
    _checkAt.clear();
    await _saveLoans();
    notifyListeners();
  }

  /// Whatever is due: home checks with this radio on a repeater's home,
  /// renewals and rechecks with it on TRAX.
  void _tick() {
    _timer?.cancel();
    _timer = null;
    if (_running > 0 || !_connector.isConnected) return;
    final radioKey = _connector.selfPublicKeyHex;
    final phone = _phone();
    if (radioKey.isEmpty || phone == null) return;
    final now = _clock();
    final homeDue = [
      for (final l in _loans)
        if (l.radioKey == radioKey &&
            (l.state == TraxLoanState.goingHome ||
                l.state == TraxLoanState.returnsByItself) &&
            l.home == phone &&
            !(_checkAt[l.key] ?? now).isAfter(now))
          l,
    ];
    if (homeDue.isNotEmpty) {
      unawaited(
        _serial(() async {
          for (final l in homeDue) {
            final loan = loanFor(l.key);
            if (loan != null && loan.homeward) await _homeCheck(loan);
          }
        }),
      );
      return;
    }
    final recheck = _recheckAt.entries
        .where((e) => !e.value.isAfter(now) && loanFor(e.key)?.trax == phone)
        .map((e) => e.key)
        .firstOrNull;
    if (recheck != null) {
      _recheckAt.remove(recheck);
      unawaited(checkOnTrax(only: recheck));
      return;
    }
    final end = tripEnd?.call();
    if (end != null &&
        _loans.any(
          (l) =>
              l.radioKey == radioKey &&
              l.state == TraxLoanState.withGroup &&
              l.trax == phone &&
              _needsRenewal(l, end, now) &&
              !(_retryAt[l.key]?.isAfter(now) ?? false),
        )) {
      unawaited(_serial(_renewDue));
      return;
    }
    _arm(now, radioKey, phone, end);
  }

  /// The next tick, at the earliest time something falls due on the
  /// frequency this radio is on; a retune ticks anew.
  void _arm(DateTime now, String radioKey, LoRaParams phone, DateTime? end) {
    DateTime? next;
    void consider(DateTime? t) {
      if (t != null && (next == null || t.isBefore(next!))) next = t;
    }

    for (final l in _loans) {
      if (l.radioKey != radioKey) continue;
      if ((l.state == TraxLoanState.goingHome ||
              l.state == TraxLoanState.returnsByItself) &&
          l.home == phone) {
        consider(_checkAt[l.key] ?? now);
      }
      if (l.state == TraxLoanState.withGroup && l.trax == phone) {
        consider(_renewalAt(l, end, now));
      }
      if (l.trax == phone) consider(_recheckAt[l.key]);
    }
    final at = next;
    if (at == null) return;
    // A second at least: nothing due can tick at the same instant twice.
    final wait = at.difference(now);
    _timer = Timer(
      (wait.isNegative ? Duration.zero : wait) + const Duration(seconds: 1),
      _tick,
    );
  }

  /// When [loan] is next renewed: now when it needs it, a day before a
  /// week-long loan runs out, never before a retry's time.
  DateTime? _renewalAt(TraxLoan loan, DateTime? end, DateTime now) {
    if (end == null) return null;
    final until = loan.until;
    final DateTime? due = _needsRenewal(loan, end, now)
        ? now
        : until != null &&
              end
                  .add(TraxRepeaterCli.afterEnd)
                  .isAfter(now.add(TraxRepeaterCli.maxLoan))
        ? until.subtract(renewWithin)
        : null;
    return due == null ? null : _later(due, _retryAt[loan.key]);
  }

  void _onConnector() {
    if (_running == 0) scheduleMicrotask(_tick);
  }

  /// One thing at a time: a Leave waits for a renewal in flight.
  Future<T> _serial<T>(Future<T> Function() body) {
    final done = Completer<T>();
    _queue = _queue.then((_) async {
      _running++;
      try {
        done.complete(await body());
      } catch (e, s) {
        appLogger.warn('Repeater work failed: $e', tag: 'TraxRepeaters');
        done.completeError(e, s);
      } finally {
        _running--;
        _work = null;
        _skip = null;
        notifyListeners();
        if (_running == 0) scheduleMicrotask(_tick);
      }
    });
    return done.future;
  }

  /// [future], or null at once on "Go without it" or at [deadline].
  Future<T?> _race<T>(Future<T?> future, {DateTime? deadline}) {
    final out = Completer<T?>();
    void end(T? v) {
      if (!out.isCompleted) out.complete(v);
    }

    future.then(end, onError: (_) => end(null));
    _skip?.future.then((_) => end(null));
    final timer = deadline == null
        ? null
        : Timer(deadline.difference(_clock()), () => end(null));
    return out.future.whenComplete(() => timer?.cancel());
  }

  /// "Go without it": the repeater being pulled or sent home now.
  void skip() {
    if (!canSkip) return;
    _skip!.complete();
    notifyListeners();
  }

  void _setWork(Contact r, TraxRepeaterTask task, int attempt) {
    _work = (key: r.publicKeyHex, name: r.name, task: task, attempt: attempt);
    notifyListeners();
  }

  /// The farthest first: most hops, an unknown path counted farthest.
  List<T> _order<T>(List<T> items, String Function(T) key) {
    int hops(T item) {
      final c = _contact(key(item));
      if (c == null) return -1;
      return c.pathLength < 0 ? 0x100 : c.pathLength;
    }

    return [...items]..sort((a, b) => hops(b).compareTo(hops(a)));
  }

  Contact? _contact(String key) =>
      _connector.contacts.where((c) => c.publicKeyHex == key).firstOrNull;

  LoRaParams? _phone() {
    final c = _connector;
    final f = c.currentFreqHz, b = c.currentBwHz, s = c.currentSf;
    final r = c.currentCr;
    if (f == null || b == null || s == null || r == null) return null;
    return LoRaParams(freqKhz: f, bwHz: b, sf: s, cr: r <= 4 ? r + 4 : r);
  }

  /// TRAX's end + 2 h, a week away at most.
  static DateTime _loanEnd(DateTime until, DateTime now) {
    final end = until.add(TraxRepeaterCli.afterEnd);
    final cap = now.add(TraxRepeaterCli.maxLoan);
    return end.isAfter(cap) ? cap : end;
  }

  static int _minutes(DateTime end, DateTime now) {
    final m = (end.difference(now).inSeconds / 60).ceil();
    return m < 1 ? 1 : m;
  }

  static DateTime? _later(DateTime? a, DateTime? b) =>
      a == null || (b != null && b.isAfter(a)) ? b : a;

  Future<void> _put(TraxLoan loan) async {
    final i = _loans.indexWhere((l) => l.key == loan.key);
    if (i < 0) {
      _loans.add(loan);
    } else {
      _loans[i] = loan;
    }
    await _saveLoans();
    notifyListeners();
  }

  Future<void> _saveLoans() => PrefsManager.instance.setString(
    _loansKey,
    jsonEncode([for (final l in _loans) l.toJson()]),
  );

  Future<void> _saveTaken() => PrefsManager.instance.setString(
    _takenKey,
    jsonEncode([for (final t in _taken) t.toJson()]),
  );

  static List<TraxTakenRepeater> _loadTaken() => [
    for (final j in _list(_takenKey)) ?TraxTakenRepeater.fromJson(j),
  ];

  static List<TraxLoan> _loadLoans() => [
    for (final j in _list(_loansKey)) ?TraxLoan.fromJson(j),
  ];

  static List<Object?> _list(String key) {
    final raw = PrefsManager.instance.getString(key);
    if (raw == null) return const [];
    try {
      return jsonDecode(raw) as List<Object?>;
    } catch (_) {
      return const [];
    }
  }

  static Future<void> _notify(TraxLoan loan) =>
      NotificationService().showTraxRepeaterNotHeard(loan.name, loan.latest);

  @override
  void dispose() {
    _timer?.cancel();
    _connector.removeListener(_onConnector);
    _link.dispose();
    super.dispose();
  }
}

/// The link through the connected radio: the app's login ladder, and
/// repeater commands with their replies matched by token.
class MeshCoreTraxRepeaterLink implements TraxRepeaterLink {
  MeshCoreTraxRepeaterLink(this._connector)
    : _commands = RepeaterCommandService(_connector) {
    _frames = _connector.receivedFrames.listen(_onFrame);
  }

  final MeshCoreConnector _connector;
  final RepeaterCommandService _commands;
  late final StreamSubscription<Uint8List> _frames;
  final _asking = <Contact>[];

  void _onFrame(Uint8List frame) {
    if (_asking.isEmpty) return;
    final parsed = parseContactMessageText(frame);
    if (parsed == null) return;
    for (final r in _asking) {
      if (listEquals(r.publicKey.sublist(0, 6), parsed.senderPrefix)) {
        _commands.handleResponse(r, parsed.text);
        return;
      }
    }
  }

  void Function(int) _tries(
    void Function(int)? onAttempt,
    bool Function()? stop,
  ) => (a) {
    if (a > 1 && (stop?.call() ?? false)) throw const _Stopped();
    onAttempt?.call(a);
  };

  @override
  Future<bool?> login(
    Contact repeater,
    String password, {
    required bool flood,
    required int attempts,
    void Function(int attempt)? onAttempt,
    bool Function()? stop,
  }) async {
    try {
      final outcome = await ServerLoginService(_connector).login(
        repeater,
        password,
        maxAttempts: attempts,
        onAttempt: _tries(onAttempt, stop),
        tag: 'TraxRepeaters',
        forceFlood: flood,
      );
      return switch (outcome.success) {
        null => null,
        false => false,
        true => outcome.isAdmin != false,
      };
    } on _Stopped {
      return null;
    }
  }

  @override
  Future<String?> command(
    Contact repeater,
    String command, {
    required bool flood,
    required int attempts,
    void Function(int attempt)? onAttempt,
    bool Function()? stop,
  }) async {
    _asking.add(repeater);
    try {
      return await _commands.sendCommand(
        repeater,
        command,
        retries: attempts,
        onAttempt: _tries(onAttempt, stop),
        plan: flood
            ? _connector.planRequestAttempts(
                repeater,
                attempts,
                floodOnly: true,
              )
            : null,
      );
    } catch (_) {
      return null;
    } finally {
      _asking.remove(repeater);
    }
  }

  @override
  void dispose() {
    unawaited(_frames.cancel());
    _commands.dispose();
  }
}

class _Stopped implements Exception {
  const _Stopped();
}
