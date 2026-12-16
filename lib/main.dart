import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import 'core/providers.dart';
import 'core/storage/secure_key_value_store.dart';
import 'features/dashboard/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = SecureKeyValueStore();
  var preferences = const Preferences();
  try {
    preferences = await Preferences.load(store);
  } catch (_) {
    preferences = const Preferences();
  }

  runApp(
    ProviderScope(
      overrides: [
        keyValueStoreProvider.overrideWithValue(store),
        initialPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const WiremitApp(),
    ),
  );
}

class WiremitApp extends ConsumerWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Wiremit',
      debugShowCheckedModeBanner: false,
      theme: WmTheme.light,
      darkTheme: WmTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      home: const DashboardScreen(),
    );
  }
}
