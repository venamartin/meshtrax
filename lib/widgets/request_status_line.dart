import 'package:material_ui/material_ui.dart';

import '../helpers/path_helper.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../models/path_selection.dart';

/// Where a request to a repeater stands: a try on its way, or none
/// answered.
class RequestProgress {
  final bool login;
  final int attempt;
  final int attempts;
  final PathSelection? route;

  /// How long this try waits for its answer, once the radio took it.
  final Duration? wait;

  const RequestProgress.asking(
    this.attempt,
    this.attempts,
    this.route,
    this.wait,
  ) : login = false;
  const RequestProgress.loggingIn(
    this.attempt,
    this.attempts,
    this.route,
    this.wait,
  ) : login = true;
  const RequestProgress.noAnswer(this.attempts)
    : login = false,
      attempt = attempts,
      route = null,
      wait = null;
}

/// What a repeater page is doing while it waits: one grey line, and under
/// it a bar that fills over the try's wait.
class RequestStatusLine extends StatelessWidget {
  final RequestProgress progress;
  final Contact contact;

  const RequestStatusLine(this.progress, this.contact, {super.key});

  /// "direct", "by flood" or "via A1B2,C3D4": the way [route] goes to
  /// [contact]. The radio's own route reads from the contact.
  static String routeWords(
    BuildContext context,
    PathSelection route,
    Contact contact,
  ) {
    final l10n = context.l10n;
    var hops = route.hopCount;
    var bytes = route.pathBytes;
    var width = route.hashSize;
    if (route.useFlood) {
      if (route.source != RouteSource.firmware || contact.pathLength < 0) {
        return l10n.request_routeFlood;
      }
      hops = contact.pathLength;
      width = contact.pathHashSize;
      bytes = contact.path.take(hops * width).toList();
    }
    if (hops == 0) return l10n.request_routeDirect;
    return l10n.request_routeVia(
      PathHelper.formatPathHex(bytes, stride: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final route = progress.route;
    final String text;
    if (route == null) {
      text = l10n.request_noAnswer(progress.attempts);
    } else {
      final way = routeWords(context, route, contact);
      text = progress.login
          ? l10n.request_tryLogin(way, progress.attempt, progress.attempts)
          : l10n.request_tryAsk(way, progress.attempt, progress.attempts);
    }
    final wait = progress.wait;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (route != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SizedBox(
                width: 160,
                child: wait == null
                    ? const LinearProgressIndicator()
                    : TweenAnimationBuilder<double>(
                        key: ValueKey((progress.login, progress.attempt)),
                        tween: Tween(begin: 0, end: 1),
                        duration: wait,
                        builder: (_, value, _) =>
                            LinearProgressIndicator(value: value),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}
