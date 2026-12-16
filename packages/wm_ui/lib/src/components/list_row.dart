import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

class WmListRow extends StatelessWidget {
  const WmListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsets.symmetric(
      horizontal: WmSpacing.screen,
      vertical: WmSpacing.md,
    ),
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: WmSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: WmType.body.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: WmType.caption.copyWith(color: c.textSecondary),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: WmSpacing.md),
              trailing!,
            ],
          ],
        ),
      ),
    );

    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: onTap == null ? row : InkWell(onTap: onTap, child: row),
    );
  }
}

class WmAvatar extends StatelessWidget {
  const WmAvatar({super.key, this.initials, this.icon, this.size = 40});

  final String? initials;
  final IconData? icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.alphaBlend(c.primary.withValues(alpha: 0.12), c.surface),
        ),
        child: icon != null
            ? Icon(icon, size: 24, color: c.primary)
            : Text(
                initials ?? '',
                style: WmType.caption.copyWith(
                  color: c.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

class WmSectionHeader extends StatelessWidget {
  const WmSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WmSpacing.screen,
        WmSpacing.xl,
        WmSpacing.sm,
        WmSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: WmType.heading.copyWith(color: c.textPrimary),
              ),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: c.primary,
                textStyle: WmType.button,
                minimumSize: const Size(48, 48),
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
