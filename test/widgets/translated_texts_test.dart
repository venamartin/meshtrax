import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/notification_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/contact_tile.dart';
import 'package:meshtrax/widgets/gif_message.dart';
import 'package:meshtrax/widgets/snr_indicator.dart';

const _url = 'https://media.giphy.com/media/inGerman001/giphy.gif';

/// A GIF download that fails when the test says so.
class _Offline extends ImageStreamCompleter {
  void fail() => reportError(exception: StateError('offline'));
}

class _Discovering extends MeshCoreConnector {
  @override
  bool get isDiscovering => true;
}

Widget _inGerman(Widget child) => MaterialApp(
  locale: const Locale('de'),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  testWidgets('a GIF that fails to load says so in the app language', (
    tester,
  ) async {
    final ui = UiViewStateService();
    await ui.initialize();
    final gif = _Offline();
    PaintingBinding.instance.imageCache.putIfAbsent(
      const NetworkImage(_url),
      () => gif,
    );
    addTearDown(PaintingBinding.instance.imageCache.clear);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: ui,
        child: _inGerman(
          const GifMessage(
            url: _url,
            backgroundColor: Colors.transparent,
            fallbackTextColor: Colors.black,
          ),
        ),
      ),
    );
    gif.fail();
    await tester.pump();

    expect(
      find.text('GIF kann nicht geladen werden\nZum Wiederholen tippen'),
      findsOneWidget,
    );
  });

  testWidgets("a contact's corrected clock is explained in the app language", (
    tester,
  ) async {
    final contact = Contact(
      publicKey: Uint8List.fromList(List.generate(32, (i) => 0x40 + i)),
      name: 'Ridge Walker',
      type: advTypeChat,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 1,
      lastSeen: DateTime(2026, 12, 27, 9),
      clockCorrected: true,
    );
    await tester.pumpWidget(
      _inGerman(
        ContactTile(
          contact: contact,
          lastSeen: contact.lastSeen,
          unreadCount: 0,
          isFavorite: false,
          onTap: () {},
          onLongPress: () {},
        ),
      ),
    );

    expect(
      find.byTooltip(
        'Die Uhr des Absenders geht falsch – angezeigt wird die Empfangszeit',
      ),
      findsOneWidget,
    );
  });

  test(
    "the top bar's signal readout during Discover is in the app language",
    () {
      final connector = _Discovering();
      addTearDown(connector.dispose);

      final texts = SNRIndicator.textsFor(
        connector,
        lookupAppLocalizations(const Locale('de')),
      );

      expect(texts.text, 'Warten');
    },
  );

  test('notification previews of reactions, GIFs and drawings are in the '
      'app language', () {
    NotificationService().setLocale(const Locale('de'));
    addTearDown(() => NotificationService().setLocale(const Locale('en')));

    expect(
      NotificationService.formatNotificationText('g:EBaCc5MjS9xu'),
      'Hat ein GIF gesendet',
    );
    expect(
      NotificationService.formatNotificationText('SVG:M10 10h80v80H10z'),
      'Hat eine Zeichnung gesendet',
    );
    expect(
      NotificationService.formatNotificationText('r:ab12:00'),
      startsWith('Hat mit '),
    );
  });
}
