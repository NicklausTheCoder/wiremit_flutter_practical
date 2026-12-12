import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/providers.dart';
import 'package:wiremit_app/core/storage/key_value_store.dart';
import 'package:wiremit_app/features/settings/theme_mode_controller.dart';

void main() {
  group('ThemeModeController', () {
    test('defaults to system when nothing is saved', () async {
      final store = InMemoryKeyValueStore();
      expect(await ThemeModeController.load(store), ThemeMode.system);
    });

    test('setMode updates state and persists the choice', () async {
      final store = InMemoryKeyValueStore();
      final container = ProviderContainer(
        overrides: [keyValueStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);

      await container.read(themeModeProvider.notifier).setMode(ThemeMode.dark);

      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(await ThemeModeController.load(store), ThemeMode.dark);
    });

    test('falls back to system for an unknown saved value', () async {
      final store = InMemoryKeyValueStore();
      await store.write('theme_mode', 'purple');
      expect(await ThemeModeController.load(store), ThemeMode.system);
    });
  });
}
