import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/navigation/routes.dart';
import 'identity_flow_controller.dart';
import 'liveness_screen.dart';

class LivenessFailedScreen extends ConsumerWidget {
  const LivenessFailedScreen({super.key, required this.timedOut});

  final bool timedOut;

  static const _tips = [
    (
      Icons.light_mode_outlined,
      'Face a window or lamp so your face is evenly lit',
    ),
    (
      Icons.face_outlined,
      'Take off glasses, hats or anything covering your face',
    ),
    (Icons.stay_current_portrait_outlined, 'Hold the phone at eye level'),
    (Icons.slow_motion_video_outlined, 'Move slowly and hold each pose'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wm;
    return Scaffold(
      body: ResultView(
        icon: timedOut
            ? Icons.timer_off_outlined
            : Icons.face_retouching_off_outlined,
        tone: WmTone.warning,
        title: timedOut
            ? 'We ran out of time'
            : 'We couldn\'t confirm it\'s you',
        message: timedOut
            ? 'We didn\'t see the movement in time. This happens often, and it\'s easy to fix.'
            : 'The movement didn\'t match what we asked for. Nothing is wrong with your account.',
        details: [
          Container(
            padding: const EdgeInsets.all(WmSpacing.lg),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(WmRadius.card),
              border: Border.all(color: c.border.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Before you try again',
                  style: WmType.heading.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: WmSpacing.sm),
                for (final (icon, tip) in _tips)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: WmSpacing.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, size: 24, color: c.primary),
                        const SizedBox(width: WmSpacing.md),
                        Expanded(
                          child: Text(
                            tip,
                            style: WmType.body.copyWith(color: c.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        primaryAction: WmButton(
          label: 'Try again',
          onPressed: () => Navigator.of(
            context,
          ).pushReplacement(wmRoute(context, (_) => const LivenessScreen())),
        ),
        secondaryAction: WmButton.text(
          label: 'Stop verifying',
          expand: true,
          onPressed: () async {
            final navigator = Navigator.of(context);
            await ref.read(identityFlowProvider.notifier).abandon();
            navigator.popUntil((route) => route.isFirst);
          },
        ),
      ),
    );
  }
}
