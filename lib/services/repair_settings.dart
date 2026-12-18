import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:traxdtp/traxdtp.dart';

import '../storage/prefs_manager.dart';

/// An ask this phone could have answered were "Help others get the rest" on
/// ([RepairSettings.offer]): heard on [channel]; [answer] answers it if its
/// turn hasn't passed, once the setting is on. Its turn passes at [until]
/// (its tier's window closes): asked about later, "just asked" would be
/// untrue.
typedef RepairOffer = ({
  String channel,
  DateTime until,
  void Function() answer,
});

/// Local repair ("Help others get the rest", docs/technical/local-repair.md):
/// the switch in App settings' Messaging card, whether its owner was asked
/// about it, and the area's answer budget, which every kind shares and a
/// restart keeps. The rules are traxdtp's ([DtpRepairer]).
class RepairSettings extends ChangeNotifier {
  RepairSettings._();

  static final RepairSettings instance = RepairSettings._();

  static const _enabledKey = 'local_repair_enabled';
  static const _askedKey = 'local_repair_asked';
  static const _budgetKey = 'local_repair_budget';

  /// Off by default: on, this phone sends the packets others ask for of a
  /// photo, voice note or TREX it holds.
  bool get enabled => PrefsManager.instance.getBool(_enabledKey) ?? false;

  /// Turns it on or off; the owner was asked about it then too.
  Future<void> setEnabled(bool on) async {
    await PrefsManager.instance.setBool(_enabledKey, on);
    await PrefsManager.instance.setBool(_askedKey, true);
    _offer = null;
    notifyListeners();
  }

  /// Whether its owner was asked to turn it on, or touched the switch: the
  /// question isn't put again.
  bool get asked => PrefsManager.instance.getBool(_askedKey) ?? false;

  Future<void> setAsked() async {
    await PrefsManager.instance.setBool(_askedKey, true);
    _offer = null;
    notifyListeners();
  }

  /// The first ask heard that this phone could have answered, while its
  /// owner wasn't asked yet: the app puts the question when it can.
  RepairOffer? get offer => _offer;
  RepairOffer? _offer;

  /// [offer] waits for the question, unless one whose turn hasn't passed
  /// does already, or the owner was asked.
  void offerFor(RepairOffer offer) {
    final waiting = _offer;
    if (asked || (waiting != null && DateTime.now().isBefore(waiting.until))) {
      return;
    }
    _offer = offer;
    notifyListeners();
  }

  /// The [offer]'s turn passed before the question could be put: it waits
  /// for the next ask this phone could answer.
  void offerPassed() {
    if (_offer == null) return;
    _offer = null;
    notifyListeners();
  }

  /// The answer packets heard in the area lately, for every kind
  /// ([DtpRepairBudget]); read from where a restart left it.
  DtpRepairBudget get budget => _budget ??= DtpRepairBudget.fromJson(
    _decode(PrefsManager.instance.getString(_budgetKey)),
    now: DateTime.now(),
  );
  DtpRepairBudget? _budget;
  Timer? _save;

  /// Writes what waits as the app goes to the background, where it may be
  /// stopped.
  AppLifecycleListener? _lifecycle;

  static Object? _decode(String? json) {
    if (json == null) return null;
    try {
      return jsonDecode(json);
    } on FormatException {
      return null;
    }
  }

  /// The [budget] counted more: it is written a moment later, or [now]
  /// (this phone's own answers, which a restart must not forget); and at
  /// the latest as the app goes to the background.
  void budgetChanged({bool now = false}) {
    _lifecycle ??= AppLifecycleListener(
      onHide: _writeWaiting,
      onPause: _writeWaiting,
      onDetach: _writeWaiting,
    );
    if (now) {
      unawaited(_write());
      return;
    }
    _save ??= Timer(const Duration(seconds: 2), () => unawaited(_write()));
  }

  void _writeWaiting() {
    if (_save != null) unawaited(_write());
  }

  Future<void> _write() async {
    _save?.cancel();
    _save = null;
    final budget = _budget;
    if (budget == null) return;
    await PrefsManager.instance.setString(
      _budgetKey,
      jsonEncode(budget.toJson(DateTime.now())),
    );
  }

  /// Writes the budget now, as a moment after a change does.
  @visibleForTesting
  Future<void> saveForTest() => _write();

  /// Forgets what it holds in memory, as a restart of the app does; what it
  /// wrote stays.
  @visibleForTesting
  void restartForTest() {
    _save?.cancel();
    _save = null;
    _lifecycle?.dispose();
    _lifecycle = null;
    _budget = null;
    _offer = null;
  }
}
