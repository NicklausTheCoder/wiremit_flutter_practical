import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens/typography.dart';

enum AmountSize { large, small }

class AmountDisplay extends StatelessWidget {
  const AmountDisplay({
    super.key,
    required this.text,
    this.semanticLabel,
    this.size = AmountSize.large,
    this.color,
    this.textAlign,
  });

  final String text;
  final String? semanticLabel;
  final AmountSize size;
  final Color? color;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final style = size == AmountSize.large ? WmType.display : WmType.amount;
    return Semantics(
      label: semanticLabel ?? text,
      excludeSemantics: true,
      child: Text(
        text,
        textAlign: textAlign,
        style: style.copyWith(color: color ?? context.wm.textPrimary),
      ),
    );
  }
}
