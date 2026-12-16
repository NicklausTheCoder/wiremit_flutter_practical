import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens/radius.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

class CardTile extends StatelessWidget {
  const CardTile({
    super.key,
    required this.number,
    required this.holder,
    required this.expiry,
    this.brand = 'VISA',
    this.cvv,
    this.badge,
    this.onTap,
    this.semanticLabel,
  });

  final String number;
  final String holder;
  final String expiry;
  final String brand;
  final String? cvv;
  final String? badge;
  final VoidCallback? onTap;
  final String? semanticLabel;

  static const _cardTop = Color(0xFF1F3B73);
  static const _cardBottom = Color(0xFF0B1730);
  static const _muted = Color(0xFFC3CCDD);

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    const white = Colors.white;

    Widget label(String text) =>
        Text(text, style: WmType.caption.copyWith(color: _muted));

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 188),
      child: Padding(
        padding: const EdgeInsets.all(WmSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'wiremit',
                  style: WmType.heading.copyWith(
                    color: white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (badge != null) ...[
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: WmSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(WmRadius.pill),
                      ),
                      child: Text(
                        badge!,
                        overflow: TextOverflow.ellipsis,
                        style: WmType.caption.copyWith(color: white),
                      ),
                    ),
                  ),
                  const SizedBox(width: WmSpacing.sm),
                ],
                Text(
                  brand,
                  style: WmType.heading.copyWith(
                    color: white,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            const SizedBox(height: WmSpacing.xl),
            Text(
              number,
              style: WmType.heading.copyWith(
                color: white,
                letterSpacing: 1.5,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: WmSpacing.xl),
            Wrap(
              spacing: WmSpacing.xl,
              runSpacing: WmSpacing.sm,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    label('Card holder'),
                    Text(holder, style: WmType.body.copyWith(color: white)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    label('Expires'),
                    Text(expiry, style: WmType.body.copyWith(color: white)),
                  ],
                ),
                if (cvv != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      label('CVV'),
                      Text(cvv!, style: WmType.body.copyWith(color: white)),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Material(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WmRadius.card),
          side: Theme.of(context).brightness == Brightness.dark
              ? BorderSide(color: c.border)
              : BorderSide.none,
        ),
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_cardTop, _cardBottom],
            ),
          ),
          child: InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}

class CardThumbnail extends StatelessWidget {
  const CardThumbnail({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 56,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: const LinearGradient(
            colors: [CardTile._cardTop, CardTile._cardBottom],
          ),
        ),
      ),
    );
  }
}
