import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'model_licences_screen.dart';

/// Shown wherever the photo model is: the Stability AI Community License
/// (IV.a.iii) asks for it. A name, so not translated.
const String kPoweredByStability = 'Powered by Stability AI';

/// The photo model's NOTICE and licences, which its licences require to go
/// with it.
class PhotoLicencesScreen extends StatelessWidget {
  final Directory dir;

  const PhotoLicencesScreen({super.key, required this.dir});

  @override
  Widget build(BuildContext context) => ModelLicencesScreen(
    dir: dir,
    title: context.l10n.photo_licencesTitle,
    heading: kPoweredByStability,
    intro: context.l10n.photo_licencesIntro,
    missing: context.l10n.photo_licencesMissing,
  );
}
