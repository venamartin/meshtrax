import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/widgets/cli_console.dart';

void main() {
  final sent = <String>[];

  Future<void> pumpConsole(WidgetTester tester) async {
    sent.clear();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: CliConsole(
          title: 'Command line',
          subtitle: 'Base',
          onSend: (command) async {
            sent.add(command);
            if (command == 'bad') throw Exception('nope');
            return '> $command ok';
          },
          quickCommands: const [CliQuickCommand('Version', 'ver')],
          helpNote: 'note',
          helpSections: (_) => const [
            CliHelpSection('General', [
              CliHelpEntry(command: 'ver', description: 'Shows the version.'),
              CliHelpEntry(
                command: 'set tx {dbm}',
                description: 'Sets the power.',
                getCommand: 'get tx',
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Future<void> type(WidgetTester tester, String command) async {
    await tester.enterText(find.byType(TextField), command);
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
  }

  testWidgets('shows each command with its reply, trimmed', (tester) async {
    await pumpConsole(tester);

    await type(tester, '  get name  ');

    expect(sent, ['get name']);
    expect(find.text('get name'), findsOneWidget);
    expect(find.text('> get name ok'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty);
  });

  testWidgets('a failed send shows as an error line', (tester) async {
    await pumpConsole(tester);

    await type(tester, 'bad');

    expect(find.text('Error: Exception: nope'), findsOneWidget);
  });

  testWidgets('quick commands send at once', (tester) async {
    await pumpConsole(tester);

    await tester.tap(find.text('Version'));
    await tester.pumpAndSettle();

    expect(sent, ['ver']);
  });

  testWidgets('up recalls the last command', (tester) async {
    await pumpConsole(tester);
    await type(tester, 'get tx');

    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump();

    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'get tx');
  });

  testWidgets('a help entry fills the input', (tester) async {
    await pumpConsole(tester);

    await tester.tap(find.byIcon(Icons.help_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shows the version.'));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'ver');
    expect(sent, isEmpty);
  });

  testWidgets("a setting's get button fills the input with the get",
      (tester) async {
    await pumpConsole(tester);

    await tester.tap(find.byIcon(Icons.help_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'get tx'));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'get tx');
    expect(sent, isEmpty);
  });

  // Review, 2026-12-22: a second command went while the first waited, got
  // "still awaiting", and the reply then wiped what was typed meanwhile.
  testWidgets('one command at a time; what is typed meanwhile stays', (
    tester,
  ) async {
    final reply = Completer<String>();
    final asked = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: CliConsole(
          title: 'Command line',
          subtitle: 'Base',
          onSend: (command) {
            asked.add(command);
            return reply.future;
          },
          quickCommands: const [CliQuickCommand('Version', 'ver')],
          helpNote: 'note',
          helpSections: (_) => const [],
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'get name');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
      reason: 'free for the next one at once',
    );

    await tester.enterText(find.byType(TextField), 'get tx');
    await tester.tap(find.byIcon(Icons.send));
    await tester.tap(find.text('Version'));
    await tester.pump();
    expect(asked, ['get name']);

    reply.complete('> Base');
    await tester.pumpAndSettle();
    expect(find.text('> Base'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'get tx',
    );
  });
}
