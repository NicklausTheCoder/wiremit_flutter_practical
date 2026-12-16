import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'status_chip.dart';

class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.message,
    required this.primaryAction,
    this.details = const [],
    this.secondaryAction,
  });

  final IconData icon;
  final WmTone tone;
  final String title;
  final String message;
  final List<Widget> details;
  final Widget primaryAction;
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final color = wmToneColor(c, tone);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(WmSpacing.screen),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: WmSpacing.xxl),
                    ExcludeSemantics(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.alphaBlend(
                            color.withValues(alpha: 0.12),
                            c.background,
                          ),
                        ),
                        child: Icon(icon, size: 40, color: color),
                      ),
                    ),
                    const SizedBox(height: WmSpacing.xl),
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: WmType.title.copyWith(color: c.textPrimary),
                      ),
                    ),
                    const SizedBox(height: WmSpacing.sm),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: WmType.body.copyWith(color: c.textSecondary),
                    ),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: WmSpacing.xl),
                      ...details,
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: WmSpacing.lg),
            primaryAction,
            if (secondaryAction != null) ...[
              const SizedBox(height: WmSpacing.sm),
              secondaryAction!,
            ],
          ],
        ),
      ),
    );
  }
}
