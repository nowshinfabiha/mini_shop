import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_shop/src/core/storage/shared_prefs_provider.dart';

const String _kThemeModeKey = 'theme_mode';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedMode = prefs.getString(_kThemeModeKey);
    if (savedMode == 'light') return ThemeMode.light;
    if (savedMode == 'dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  Future<void> toggleTheme(Brightness currentPlatformBrightness) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final iscurrentlyDark = state == ThemeMode.dark ||
        (state == ThemeMode.system && currentPlatformBrightness == Brightness.dark);
    final nextMode = iscurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    state = nextMode;
    await prefs.setString(_kThemeModeKey, nextMode == ThemeMode.light ? 'light' : 'dark');
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
