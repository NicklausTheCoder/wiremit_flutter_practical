import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

void main() => runApp(const WiremitApp());

class WiremitApp extends StatelessWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wiremit',
      debugShowCheckedModeBanner: false,
      theme: WmTheme.light,
      darkTheme: WmTheme.dark,
      themeMode: ThemeMode.system,
      home: const _ThemePreview(),
    );
  }
}

/// TEMPORARY: checks tokens in light and dark. Delete once the dashboard exists.
class _ThemePreview extends StatelessWidget {
  const _ThemePreview();

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<WmColors>()!;
    return Scaffold(
      appBar: AppBar(title: const Text('Theme preview')),
      body: ListView(
        padding: const EdgeInsets.all(WmSpacing.screen),
        children: [
          Text(
            'USD 1,240.50',
            style: WmType.display.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: WmSpacing.lg),
          Text('Title', style: Theme.of(context).textTheme.titleLarge),
          Text('Heading', style: Theme.of(context).textTheme.titleMedium),
          Text('Body text', style: Theme.of(context).textTheme.bodyMedium),
          Text('Caption', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: WmSpacing.xl),
          for (final entry in {
            'primary': c.primary,
            'surface': c.surface,
            'success': c.success,
            'warning': c.warning,
            'error': c.error,
            'border': c.border,
          }.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: WmSpacing.sm),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: entry.value,
                      borderRadius: BorderRadius.circular(WmRadius.card),
                      border: Border.all(color: c.border),
                    ),
                  ),
                  const SizedBox(width: WmSpacing.md),
                  Text(entry.key),
                ],
              ),
            ),
          const SizedBox(height: WmSpacing.lg),
          const TextField(decoration: InputDecoration(hintText: 'Input field')),
        ],
      ),
    );
  }
}
