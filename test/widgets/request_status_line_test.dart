import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/widgets/request_status_line.dart';

Contact _repeater(int pathLength, List<int> path) => Contact(
      publicKey: Uint8List.fromList(List.generate(32, (i) => i)),
      name: 'Ridge',
      type: advTypeRepeater,
      pathLength: pathLength,
      path: Uint8List.fromList(path),
      pathHashSize: 2,
      lastSeen: DateTime(2026, 12, 1),
    );

PathSelection _route(List<int> bytes, {RouteSource? source}) => PathSelection(
      pathBytes: bytes,
      hopCount: bytes.length ~/ 2,
      hashSize: 2,
      useFlood: false,
      source: source,
    );

void main() {
  testWidgets('the way a try goes, in words', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (c) {
        context = c;
        return RequestStatusLine(
          RequestProgress.asking(1, 3, _route(const []), null),
          _repeater(-1, const []),
        );
      }),
    ));
    expect(find.text('Asking direct, try 1 of 3'), findsOneWidget);
    // Until the radio took it, the bar only runs.
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      isNull,
    );

    String words(PathSelection route, Contact contact) =>
        RequestStatusLine.routeWords(context, route, contact);
    final none = _repeater(-1, const []);

    expect(words(_route(const []), none), 'direct');
    expect(
      words(_route(const [0xA1, 0xB2, 0xC3, 0xD4], source: RouteSource.graph),
          none),
      'via A1B2,C3D4',
    );
    expect(words(const PathSelection.flood(2), _repeater(0, const [])),
        'by flood');
    // The radio's own route: what the contact holds.
    const radios = PathSelection.flood(2, source: RouteSource.firmware);
    expect(words(radios, none), 'by flood');
    expect(words(radios, _repeater(0, const [])), 'direct');
    expect(words(radios, _repeater(1, const [0xA1, 0xB2, 0, 0])), 'via A1B2');
  });

  testWidgets('the bar fills over the wait, and none after no answer',
      (tester) async {
    Widget line(RequestProgress p) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RequestStatusLine(p, _repeater(0, const [])),
        );
    double? bar() => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value;

    await tester.pumpWidget(line(RequestProgress.asking(
        1, 3, _route(const []), const Duration(seconds: 6))));
    expect(bar(), 0);
    await tester.pump(const Duration(seconds: 3));
    expect(bar(), closeTo(0.5, 0.01));
    await tester.pump(const Duration(seconds: 3));
    expect(bar(), 1);

    // The next try starts its own.
    await tester.pumpWidget(line(RequestProgress.asking(
        2, 3, _route(const []), const Duration(seconds: 6))));
    expect(bar(), 0);

    await tester.pumpWidget(line(const RequestProgress.noAnswer(3)));
    expect(find.text('No answer after 3 tries'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
}
