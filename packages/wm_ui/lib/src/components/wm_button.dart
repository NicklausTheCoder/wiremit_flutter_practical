import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/radius.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

enum WmButtonVariant { primary, secondary, text }

class WmButton extends StatelessWidget {
  const WmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = WmButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  const WmButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  }) : variant = WmButtonVariant.secondary;

  const WmButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : variant = WmButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final WmButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final enabled = onPressed != null && !loading;
    final height = variant == WmButtonVariant.primary ? 52.0 : 48.0;

    final foreground = switch (variant) {
      WmButtonVariant.primary => c.onPrimary,
      _ => c.primary,
    };

    final content = loading
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: foreground,
              semanticsLabel: '$label, in progress',
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: WmSpacing.sm),
              ],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(48, height)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: WmSpacing.xl, vertical: WmSpacing.md),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(WmRadius.pill)),
        ),
      ),
      textStyle: const WidgetStatePropertyAll(WmType.button),
      animationDuration: WmMotion.of(context),
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (variant != WmButtonVariant.primary) return Colors.transparent;
        if (states.contains(WidgetState.disabled)) {
          return loading ? c.primary : c.border.withValues(alpha: 0.35);
        }
        if (states.contains(WidgetState.pressed)) return c.primaryPressed;
        return c.primary;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled) && !loading) {
          return c.textSecondary;
        }
        if (variant != WmButtonVariant.primary &&
            states.contains(WidgetState.pressed)) {
          return c.primaryPressed;
        }
        return foreground;
      }),
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => variant == WmButtonVariant.primary
            ? Colors.transparent
            : c.primary.withValues(alpha: 0.08),
      ),
      side: variant == WmButtonVariant.secondary
          ? WidgetStateProperty.resolveWith(
              (states) => BorderSide(
                color: states.contains(WidgetState.disabled)
                    ? c.border.withValues(alpha: 0.5)
                    : c.primary,
                width: 1.5,
              ),
            )
          : null,
    );

    final callback = enabled ? onPressed : null;
    final Widget button = switch (variant) {
      WmButtonVariant.primary => FilledButton(
        style: style,
        onPressed: callback,
        child: content,
      ),
      WmButtonVariant.secondary => OutlinedButton(
        style: style,
        onPressed: callback,
        child: content,
      ),
      WmButtonVariant.text => TextButton(
        style: style,
        onPressed: callback,
        child: content,
      ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
