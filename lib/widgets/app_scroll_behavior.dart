import 'package:material_ui/material_ui.dart';

/// On iOS a drag on a list or page closes the keyboard: the iPhone keyboard
/// has no key that closes it, and there is no Back gesture.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) => getPlatform(context) == TargetPlatform.iOS
      ? ScrollViewKeyboardDismissBehavior.onDrag
      : super.getKeyboardDismissBehavior(context);
}
