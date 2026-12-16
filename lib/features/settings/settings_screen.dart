import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/dev/debug_settings.dart';
import '../../core/providers.dart';
import '../../domain/liveness.dart';
import '../dashboard/dashboard_controller.dart';
import '../shared/presenters.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wm;
    final mode = ref.watch(themeModeProvider);
    final debug = ref.watch(debugSettingsProvider);
    final debugNotifier = ref.read(debugSettingsProvider.notifier);
    final data = ref.watch(dashboardControllerProvider).valueOrNull;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(
        WmSpacing.screen,
        WmSpacing.xl,
        WmSpacing.screen,
        WmSpacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title.toUpperCase(),
          style: WmType.caption.copyWith(
            color: c.textSecondary,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: WmSpacing.xl),
        children: [
          if (data != null)
            WmListRow(
              leading: WmAvatar(initials: data.customer.initials, size: 48),
              title: data.customer.fullName,
              subtitle: 'Identity: ${data.identityStatus.label}',
            ),
          section('Appearance'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: WmSpacing.screen),
            child: WmSegmentedControl<ThemeMode>(
              segments: const [
                WmSegment(ThemeMode.system, 'System'),
                WmSegment(ThemeMode.light, 'Light'),
                WmSegment(ThemeMode.dark, 'Dark'),
              ],
              selected: mode,
              onChanged: ref.read(themeModeProvider.notifier).setMode,
            ),
          ),
          section('Developer'),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: WmSpacing.screen,
            ),
            title: const Text('Fail dashboard loading'),
            subtitle: const Text('Pull to refresh or retry to see the error'),
            value: debug.failDashboard,
            onChanged: debugNotifier.setFailDashboard,
          ),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: WmSpacing.screen,
            ),
            title: const Text('Card not eligible for wallet'),
            subtitle: const Text(
              'Adding to a wallet fails after the code is sent',
            ),
            value: debug.cardNotEligible,
            onChanged: debugNotifier.setCardNotEligible,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              WmSpacing.screen,
              WmSpacing.md,
              WmSpacing.screen,
              WmSpacing.sm,
            ),
            child: Text(
              'Liveness check result',
              style: WmType.body.copyWith(color: c.textPrimary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: WmSpacing.screen),
            child: WmSegmentedControl<LivenessFailMode>(
              segments: const [
                WmSegment(LivenessFailMode.none, 'Pass'),
                WmSegment(LivenessFailMode.wrongPose, 'Fail'),
                WmSegment(LivenessFailMode.timeout, 'Time out'),
              ],
              selected: debug.liveness,
              onChanged: debugNotifier.setLiveness,
            ),
          ),
          const SizedBox(height: WmSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: WmSpacing.screen),
            child: WmButton.secondary(
              label: 'Reload dashboard',
              onPressed: ref.read(dashboardControllerProvider.notifier).retry,
            ),
          ),
        ],
      ),
    );
  }
}
