import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/storage/key_value_store.dart';

const _themeModeKey = 'theme_mode';

/// The saved theme mode, read once before the app starts so there's no flash
/// of the wrong theme on launch. Overridden in main().
final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(initialThemeModeProvider);

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref.read(keyValueStoreProvider).write(_themeModeKey, mode.name);
  }

  static Future<ThemeMode> load(KeyValueStore store) async {
    final saved = await store.read(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
