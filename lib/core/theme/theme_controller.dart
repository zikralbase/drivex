import 'package:material_ui/material_ui.dart';

/// Holds the current theme mode and lets any widget toggle it.
/// We start with a simple ValueNotifier; easy to migrate to Riverpod later.
class ThemeController {
  ThemeController._();

  static final ValueNotifier<ThemeMode> mode =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  static void toggle() {
    final current = mode.value;
    if (current == ThemeMode.dark) {
      mode.value = ThemeMode.light;
    } else {
      mode.value = ThemeMode.dark;
    }
  }
}