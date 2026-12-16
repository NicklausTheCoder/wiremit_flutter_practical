import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/navigation/routes.dart';
import '../../domain/models.dart';
import 'identity_flow_controller.dart';
import 'liveness_screen.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  bool _consent = false;

  Future<void> _submit() async {
    final navigator = Navigator.of(context);
    await ref.read(identityFlowProvider.notifier).submit();
    if (!mounted) return;
    navigator.pushReplacement(
      wmRoute(context, (_) => const IdentitySubmittedScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final flow = ref.watch(identityFlowProvider);
    final notifier = ref.read(identityFlowProvider.notifier);
    final document = flow.document;
    final selfie = flow.selfie;

    return Scaffold(
      appBar: AppBar(title: const Text('Check your photos')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  WmSpacing.screen,
                  0,
                  WmSpacing.screen,
                  WmSpacing.lg,
                ),
                children: [
                  const StepIndicator(total: 3, current: 3, label: 'Review'),
                  const SizedBox(height: WmSpacing.lg),
                  _PhotoRow(
                    title: flow.documentType.pageName,
                    subtitle: document == null
                        ? 'Missing. Take it again'
                        : document.isPdf
                        ? document.fileName ?? 'PDF uploaded'
                        : 'Clear and readable',
                    thumbnail: document == null || document.isPdf
                        ? Icon(
                            document == null
                                ? Icons.badge_outlined
                                : Icons.picture_as_pdf_outlined,
                            color: c.primary,
                          )
                        : Image.memory(document.preview, fit: BoxFit.cover),
                    onRetake: () async {
                      await notifier.retakeDocument();
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: WmSpacing.md),
                  _PhotoRow(
                    title: 'Selfie check',
                    subtitle: selfie == null
                        ? 'Missing. Try again'
                        : 'Liveness passed',
                    circle: true,
                    thumbnail: selfie == null
                        ? Icon(Icons.face_outlined, color: c.primary)
                        : Image.memory(selfie.preview, fit: BoxFit.cover),
                    onRetake: () async {
                      await notifier.retakeSelfie();
                      if (context.mounted) {
                        Navigator.of(context).pushReplacement(
                          wmRoute(context, (_) => const LivenessScreen()),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: WmSpacing.xl),
                  MergeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _consent,
                          onChanged: (v) =>
                              setState(() => _consent = v ?? false),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: WmSpacing.md),
                            child: Text(
                              'I confirm these photos are of me and agree to '
                              'Wiremit checking them to verify my identity.',
                              style: WmType.caption.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: WmSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: WmSpacing.md,
                        ),
                        child: Icon(
                          Icons.lock_outline,
                          size: 20,
                          color: c.textSecondary,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Your photos are encrypted on this phone and deleted '
                          'once submitted.',
                          style: WmType.caption.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WmSpacing.screen,
                WmSpacing.sm,
                WmSpacing.screen,
                WmSpacing.lg,
              ),
              child: WmButton(
                label: 'Submit',
                loading: flow.submitting,
                onPressed: _consent && flow.readyToSubmit ? _submit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoRow extends StatelessWidget {
  const _PhotoRow({
    required this.title,
    required this.subtitle,
    required this.thumbnail,
    required this.onRetake,
    this.circle = false,
  });

  final String title;
  final String subtitle;
  final Widget thumbnail;
  final VoidCallback onRetake;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Container(
      padding: const EdgeInsets.only(left: WmSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border.withValues(alpha: 0.35)),
      ),
      child: WmListRow(
        padding: const EdgeInsets.symmetric(vertical: WmSpacing.md),
        leading: ExcludeSemantics(
          child: Container(
            width: 56,
            height: 56,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.background,
              shape: circle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: circle
                  ? null
                  : BorderRadius.circular(WmRadius.input),
            ),
            child: thumbnail,
          ),
        ),
        title: title,
        subtitle: subtitle,
        trailing: WmButton.text(label: 'Retake', onPressed: onRetake),
      ),
    );
  }
}

class IdentitySubmittedScreen extends StatelessWidget {
  const IdentitySubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResultView(
        icon: Icons.verified_user_outlined,
        tone: WmTone.success,
        title: 'Thanks, we\'re checking your details',
        message:
            'This usually takes a few minutes. We\'ll let you know when '
            'your card is unlocked. Your photos have been deleted from this '
            'phone.',
        primaryAction: WmButton(
          label: 'Back to home',
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
    );
  }
}
