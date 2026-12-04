import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../library/presentation/library_providers.dart';

/// Light or dark mode. Starts with the Windows setting until the user picks
/// one; that choice is remembered for the next launch.
class AppThemeMode extends Notifier<ThemeMode> {
  static const String settingKey = 'theme';

  @override
  ThemeMode build() => ThemeMode.system;

  /// Applies the choice saved last time, if any.
  void restore(String? saved) {
    for (final mode in ThemeMode.values) {
      if (mode.name == saved) state = mode;
    }
  }

  void set(ThemeMode mode) {
    state = mode;
    ref.read(libraryStoreProvider).setSetting(settingKey, mode.name);
  }

  /// Switches away from the mode currently shown.
  void toggle(Brightness current) =>
      set(current == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
}

final themeModeProvider =
    NotifierProvider<AppThemeMode, ThemeMode>(AppThemeMode.new);
