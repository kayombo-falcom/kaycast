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
    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      if (mode.name == saved) state = mode;
    }
  }

  /// Switches away from the mode currently shown.
  void toggle(Brightness current) {
    state = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    ref.read(libraryStoreProvider).setSetting(settingKey, state.name);
  }
}

final themeModeProvider =
    NotifierProvider<AppThemeMode, ThemeMode>(AppThemeMode.new);
