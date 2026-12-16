import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/radius.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

class WmSegment<T> {
  const WmSegment(this.value, this.label);

  final T value;
  final String label;
}

class WmSegmentedControl<T> extends StatelessWidget {
  const WmSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<WmSegment<T>> segments;
  final T selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final duration = WmMotion.of(context);

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.pill),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          for (final segment in segments)
            Expanded(
              child: Semantics(
                button: true,
                selected: segment.value == selected,
                inMutuallyExclusiveGroup: true,
                label: segment.label,
                excludeSemantics: true,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onChanged == null
                      ? null
                      : () => onChanged!(segment.value),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: WmSpacing.touchTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(WmSpacing.xs),
                      child: AnimatedContainer(
                        duration: duration,
                        curve: WmMotion.curve,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                          horizontal: WmSpacing.sm,
                          vertical: WmSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: segment.value == selected
                              ? c.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(WmRadius.pill),
                        ),
                        child: Text(
                          segment.label,
                          textAlign: TextAlign.center,
                          style: WmType.button.copyWith(
                            color: segment.value == selected
                                ? c.onPrimary
                                : c.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
