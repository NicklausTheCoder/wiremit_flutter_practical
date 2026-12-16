import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens/colors.dart';
import '../tokens/radius.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

enum WmTone { success, warning, error, neutral, info }

Color wmToneColor(WmColors c, WmTone tone) => switch (tone) {
  WmTone.success => c.success,
  WmTone.warning => c.warning,
  WmTone.error => c.error,
  WmTone.neutral => c.textSecondary,
  WmTone.info => c.primary,
};

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.tone});

  final String label;
  final WmTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final fg = wmToneColor(c, tone);
    return Semantics(
      label: 'Status: $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.md,
          vertical: WmSpacing.xs / 2,
        ),
        decoration: BoxDecoration(
          color: Color.alphaBlend(fg.withValues(alpha: 0.10), c.surface),
          borderRadius: BorderRadius.circular(WmRadius.pill),
          border: Border.all(color: fg.withValues(alpha: 0.5)),
        ),
        child: Text(
          label,
          style: WmType.caption.copyWith(
            color: fg,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
