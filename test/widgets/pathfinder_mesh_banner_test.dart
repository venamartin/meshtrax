import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/services/path_graph/graph_book.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/widgets/pathfinder_mesh_banner.dart';
import 'package:path_graph/path_graph.dart';
import 'package:provider/provider.dart';

// The chats list says when the repeaters heard are those of another graph
// of the same preset, and offers to switch to it.
class _Service extends PathGraphService {
  MeshSuggestion? suggestion;
  var accepted = 0;
  var dismissed = 0;

  @override
  MeshSuggestion? get meshSuggestion => suggestion;

  @override
  Future<void> acceptMeshSuggestion() async => accepted++;

  @override
  Future<void> dismissMeshSuggestion() async => dismissed++;
}

const _mesh = MeshId(freqKHz: 910525, bwHz: 62500, sf: 7, cr: 5);
const _monterey = GraphEntry(id: 'm910525_62500_7_5', mesh: _mesh, name: 'Monterey Bay');
const _washington =
    GraphEntry(id: 'm910525_62500_7_5_g2', mesh: _mesh, name: 'Washington');

void main() {
  Future<_Service> pump(WidgetTester tester, MeshSuggestion? suggestion) async {
    final service = _Service()..suggestion = suggestion;
    await tester.pumpWidget(ChangeNotifierProvider<PathGraphService>.value(
      value: service,
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: PathfinderMeshBanner()),
      ),
    ));
    return service;
  }

  testWidgets('nothing to suggest, nothing shown', (tester) async {
    await pump(tester, null);
    expect(find.text('A different mesh?'), findsNothing);
  });

  testWidgets('a graph that knows them: switch, or keep this one',
      (tester) async {
    final service = await pump(
      tester,
      const MeshSuggestion(current: _washington, other: _monterey),
    );
    expect(
        find.text('Most repeaters heard since connecting are in the '
            'Pathfinder graph “Monterey Bay”, not “Washington”. Switch to it?'),
        findsOneWidget);
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    expect(service.accepted, 1);

    await tester.tap(find.text('Keep this one'));
    expect(service.dismissed, 1);
  });
}
