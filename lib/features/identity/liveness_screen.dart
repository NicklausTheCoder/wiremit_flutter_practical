import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/dev/debug_settings.dart';
import '../../core/formatting/formatters.dart';
import '../../core/navigation/routes.dart';
import '../../domain/liveness.dart';
import '../shared/presenters.dart';
import 'camera_pane.dart';
import 'identity_flow_controller.dart';
import 'liveness_failed_screen.dart';
import 'review_screen.dart';

class LivenessScreen extends ConsumerStatefulWidget {
  const LivenessScreen({super.key});

  @override
  ConsumerState<LivenessScreen> createState() => _LivenessScreenState();
}

class _LivenessScreenState extends ConsumerState<LivenessScreen> {
  static const _tick = Duration(milliseconds: 100);

  final _camera = GlobalKey<CameraPaneState>();
  late final LivenessSession _session;
  Timer? _timer;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    final mode = ref.read(debugSettingsProvider).liveness;
    _session = LivenessSession(
      checks: LivenessSession.randomChecks(),
      detector: SimulatedPoseDetector(mode: mode),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onCameraStatus(CameraPaneStatus status) {
    final canRun =
        status == CameraPaneStatus.ready || status == CameraPaneStatus.noCamera;
    if (canRun && _timer == null) {
      _timer = Timer.periodic(_tick, (_) => _advance());
    } else if (!canRun) {
      _timer?.cancel();
      _timer = null;
    }
    setState(() {});
  }

  void _advance() {
    final passedCheck = _session.advance(_tick);
    if (passedCheck) HapticFeedback.lightImpact();
    if (_session.status != LivenessStatus.inProgress) {
      _timer?.cancel();
      _finish();
    }
    if (mounted) setState(() {});
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    final navigator = Navigator.of(context);

    if (_session.status == LivenessStatus.passed) {
      HapticFeedback.mediumImpact();
      final bytes = await _camera.currentState?.capture();
      if (bytes != null) {
        await ref.read(identityFlowProvider.notifier).saveSelfie(bytes);
      }
      if (!mounted) return;
      navigator.pushReplacement(wmRoute(context, (_) => const ReviewScreen()));
      return;
    }

    HapticFeedback.heavyImpact();
    navigator.pushReplacement(
      wmRoute(
        context,
        (_) => LivenessFailedScreen(
          timedOut: _session.status == LivenessStatus.timedOut,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final session = _session;
    final running = _timer != null;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Selfie check'),
        actions: [
          IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            WmSpacing.screen,
            0,
            WmSpacing.screen,
            WmSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StepIndicator(total: 3, current: 2, label: 'Liveness'),
              const SizedBox(height: WmSpacing.lg),
              Expanded(
                child: CameraPane(
                  key: _camera,
                  lens: CameraLensDirection.front,
                  shape: CameraFrameShape.face,
                  progress: session.overallProgress,
                  explanation:
                      'We use your front camera to check it\'s really '
                      'you. Nothing is recorded; one still photo is encrypted '
                      'on this phone and deleted once you submit.',
                  onStatusChanged: _onCameraStatus,
                ),
              ),
              const SizedBox(height: WmSpacing.lg),
              Semantics(
                liveRegion: true,
                child: Text(
                  running ? session.current.prompt : 'Get ready',
                  textAlign: TextAlign.center,
                  style: WmType.title.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: WmSpacing.xs),
              Text(
                running
                    ? 'Good light, no glasses or hat · '
                          '${Formatters.countdown(session.timeLeft)} left'
                    : 'Good light, no glasses or hat',
                textAlign: TextAlign.center,
                style: WmType.caption.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: WmSpacing.md),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: WmSpacing.sm,
                runSpacing: WmSpacing.sm,
                children: [
                  for (var i = 0; i < session.checks.length; i++)
                    StatusChip(
                      label: i < session.completed
                          ? '✓ ${session.checks[i].short}'
                          : session.checks[i].short,
                      tone: i < session.completed
                          ? WmTone.success
                          : i == session.completed
                          ? WmTone.info
                          : WmTone.neutral,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
