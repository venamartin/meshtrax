import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// A downloaded model's NOTICE and licences, which its licences require to
/// go with it: the files in [dir] under [heading] and [intro], or [missing]
/// when they aren't here.
class ModelLicencesScreen extends StatelessWidget {
  const ModelLicencesScreen({
    super.key,
    required this.dir,
    required this.title,
    required this.heading,
    required this.intro,
    required this.missing,
  });

  final Directory dir;
  final String title;
  final String heading;
  final String intro;
  final String missing;

  /// The NOTICE files first, then the licences by name.
  List<File> get _files {
    if (!dir.existsSync()) return const [];
    int rank(File f) => f.uri.pathSegments.last.startsWith('NOTICE') ? 0 : 1;
    return dir.listSync().whereType<File>().toList()..sort(
      (a, b) => rank(a) != rank(b)
          ? rank(a).compareTo(rank(b))
          : a.path.compareTo(b.path),
    );
  }

  @override
  Widget build(BuildContext context) {
    final files = _files;
    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(heading, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(intro),
          const SizedBox(height: 12),
          if (files.isEmpty) Text(missing),
          for (final f in files)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(f.uri.pathSegments.last),
              children: [
                SelectableText(
                  f.readAsStringSync(),
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
