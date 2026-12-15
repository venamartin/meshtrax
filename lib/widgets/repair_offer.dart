import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../services/repair_settings.dart';

/// Asks whether to turn on "Help others get the rest", after someone on
/// [channel] asked for pieces this phone has. True for Turn on; Not now, a
/// tap outside or Back say no.
Future<bool> showRepairOffer(BuildContext context, String channel) async {
  final on = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.repair_offerTitle),
        content: SingleChildScrollView(
          child: Text(l10n.repair_offerBody(channel)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.repair_notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.repair_turnOn),
          ),
        ],
      );
    },
  );
  return on ?? false;
}

/// Puts the question of local repair once ([RepairSettings.offer]), over
/// whatever screen is open: when an ask came that this phone could have
/// answered, the app is in front, and no dialog, sheet or recording is open
/// over the screen; else it looks again a moment later. Showing it counts
/// as asked, whatever the answer. Turn on answers that ask too, if its turn
/// hasn't passed.
class RepairOffers {
  RepairOffers(this.navigatorKey, {RepairSettings? settings})
    : settings = settings ?? RepairSettings.instance;

  final GlobalKey<NavigatorState> navigatorKey;
  final RepairSettings settings;

  /// How long it waits before looking again, while it can't ask.
  static const Duration again = Duration(seconds: 2);

  Timer? _again;
  bool _asking = false;

  void start() {
    settings.addListener(_check);
    _check();
  }

  void dispose() {
    settings.removeListener(_check);
    _again?.cancel();
  }

  void _check() {
    final offer = settings.offer;
    if (offer == null || _asking || settings.asked) {
      _again?.cancel();
      _again = null;
      return;
    }
    final navigator = navigatorKey.currentState;
    final context = navigatorKey.currentContext;
    if (navigator == null ||
        context == null ||
        !_inFront ||
        _somethingOpen(navigator)) {
      _again ??= Timer(again, () {
        _again = null;
        _check();
      });
      return;
    }
    unawaited(_ask(context, offer));
  }

  Future<void> _ask(BuildContext context, RepairOffer offer) async {
    _asking = true;
    unawaited(settings.setAsked());
    final on = await showRepairOffer(context, offer.channel);
    _asking = false;
    if (!on) return;
    await settings.setEnabled(true);
    offer.answer();
  }

  static bool get _inFront {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  /// Whether a dialog or a sheet (a voice note's recording too) is open
  /// over the screen: the top route is a popup's.
  static bool _somethingOpen(NavigatorState navigator) {
    Route<Object?>? top;
    navigator.popUntil((route) {
      top = route;
      return true;
    });
    return top is PopupRoute;
  }
}
