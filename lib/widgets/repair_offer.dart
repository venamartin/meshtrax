import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../services/notification_service.dart';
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

/// Puts the question of local repair once ([RepairSettings.offer]): when an
/// ask came that this phone could have answered, the app is in front, and
/// its main screen or a chat is open with nothing over it (no dialog, sheet
/// or recording, nor a full-screen page such as the camera or the photo
/// editor). In front but elsewhere, it looks again a moment later; away, it
/// looks again when the app is back in front. When the ask's turn passes
/// first ([RepairOffer.until]), the question waits for the next ask this
/// phone could answer. Showing it counts as asked, whatever the answer.
/// Turn on answers that ask too, if its turn hasn't passed.
class RepairOffers {
  RepairOffers(
    this.navigatorKey, {
    RepairSettings? settings,
    Set<Route<dynamic>>? chats,
  }) : settings = settings ?? RepairSettings.instance,
       chats = chats ?? NotificationService.chatRoutes;

  final GlobalKey<NavigatorState> navigatorKey;
  final RepairSettings settings;

  /// The pages showing a chat ([NotificationService.chatRoutes]).
  final Set<Route<dynamic>> chats;

  /// How long it waits before looking again, in front.
  static const Duration again = Duration(seconds: 2);

  Timer? _again;
  AppLifecycleListener? _lifecycle;
  bool _asking = false;

  /// Whether it looks again in a moment ([again]).
  @visibleForTesting
  bool get looking => _again != null;

  void start() {
    settings.addListener(_check);
    _lifecycle = AppLifecycleListener(onResume: _check, onHide: _stop);
    _check();
  }

  void dispose() {
    settings.removeListener(_check);
    _lifecycle?.dispose();
    _stop();
  }

  void _stop() {
    _again?.cancel();
    _again = null;
  }

  void _check() {
    _stop();
    final offer = settings.offer;
    if (offer == null || _asking || settings.asked) return;
    if (!DateTime.now().isBefore(offer.until)) {
      settings.offerPassed();
      return;
    }
    if (!_inFront) return;
    final navigator = navigatorKey.currentState;
    final context = navigatorKey.currentContext;
    if (navigator == null || context == null || !_calm(navigator)) {
      _again = Timer(again, _check);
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

  /// Whether the top page is the app's main screen or a chat ([chats]),
  /// with no dialog or sheet (a voice note's recording too) over it.
  bool _calm(NavigatorState navigator) {
    Route<Object?>? top;
    navigator.popUntil((route) {
      top = route;
      return true;
    });
    final page = top;
    return page != null &&
        page is! PopupRoute &&
        (page.isFirst || chats.contains(page));
  }
}
