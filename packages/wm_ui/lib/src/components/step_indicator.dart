import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/radius.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.total,
    required this.current,
    this.label,
  });

  final int total;
  final int current;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final text = 'Step $current of $total${label == null ? '' : ': $label'}';
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (var i = 1; i <= total; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: WmMotion.of(context),
                    curve: WmMotion.curve,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= current
                          ? c.primary
                          : c.border.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(WmRadius.pill),
                    ),
                  ),
                ),
                if (i < total) const SizedBox(width: WmSpacing.xs),
              ],
            ],
          ),
          const SizedBox(height: WmSpacing.sm),
          Text(text, style: WmType.caption.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}
