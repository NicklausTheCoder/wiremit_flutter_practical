import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage/key_value_store.dart';

final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => throw UnimplementedError('keyValueStoreProvider must be overridden'),
);

class Preferences {
  const Preferences({
    this.themeMode = ThemeMode.system,
    this.balanceHidden = false,
  });

  final ThemeMode themeMode;
  final bool balanceHidden;

  static const themeKey = 'theme_mode';
  static const balanceKey = 'balance_hidden';

  static Future<Preferences> load(KeyValueStore store) async {
    final theme = await store.read(themeKey);
    final hidden = await store.read(balanceKey);
    return Preferences(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => ThemeMode.system,
      ),
      balanceHidden: hidden == 'true',
    );
  }
}

final initialPreferencesProvider = Provider<Preferences>(
  (ref) => const Preferences(),
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(initialPreferencesProvider).themeMode;

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref
        .read(keyValueStoreProvider)
        .write(Preferences.themeKey, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class BalanceVisibilityController extends Notifier<bool> {
  @override
  bool build() => ref.watch(initialPreferencesProvider).balanceHidden;

  Future<void> toggle() async {
    state = !state;
    await ref
        .read(keyValueStoreProvider)
        .write(Preferences.balanceKey, state.toString());
  }
}

final balanceHiddenProvider =
    NotifierProvider<BalanceVisibilityController, bool>(
      BalanceVisibilityController.new,
    );
