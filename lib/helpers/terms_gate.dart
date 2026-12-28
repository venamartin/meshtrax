import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../storage/prefs_manager.dart';

/// One-time, first-launch acceptance of the content policy / Terms of Use.
///
/// Required for a user-generated-content app: users must agree not to send
/// objectionable content before they can use the app. The acceptance is stored
/// locally so the prompt only appears once.
class TermsGate {
  TermsGate._();

  static const String _acceptedKey = 'terms_accepted_v1';

  static bool get isAccepted {
    try {
      return PrefsManager.instance.getBool(_acceptedKey) ?? false;
    } catch (_) {
      return true; // prefs unavailable (e.g. tests) — don't block.
    }
  }

  static Future<void> _setAccepted() async {
    try {
      await PrefsManager.instance.setBool(_acceptedKey, true);
    } catch (_) {}
  }

  /// Shows a non-dismissible content-policy dialog if the user hasn't accepted
  /// yet. Declining exits the app.
  static Future<void> ensureAccepted(BuildContext context) async {
    if (isAccepted) return;
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(dialogContext.l10n.terms_title),
          content: SingleChildScrollView(
            child: Text(dialogContext.l10n.terms_body),
          ),
          actions: [
            TextButton(
              onPressed: () => SystemNavigator.pop(),
              child: Text(dialogContext.l10n.terms_decline),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogContext.l10n.terms_agree),
            ),
          ],
        ),
      ),
    );
    if (accepted == true) {
      await _setAccepted();
    }
  }
}
