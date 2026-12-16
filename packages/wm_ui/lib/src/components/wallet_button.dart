import 'package:flutter/material.dart';

import '../tokens/radius.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

enum WalletPlatform { apple, google }

class WalletButton extends StatelessWidget {
  const WalletButton({
    super.key,
    required this.platform,
    required this.onPressed,
  });

  final WalletPlatform platform;
  final VoidCallback? onPressed;

  String get label => switch (platform) {
    WalletPlatform.apple => 'Add to Apple Wallet',
    WalletPlatform.google => 'Add to Google Wallet',
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = platform == WalletPlatform.apple
        ? BorderRadius.circular(WmRadius.input)
        : BorderRadius.circular(WmRadius.pill);
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: isDark
          ? const BorderSide(color: Color(0xFF747775))
          : BorderSide.none,
    );

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: Material(
          color: Colors.black,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: WmSpacing.xl,
                  vertical: WmSpacing.md,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      platform == WalletPlatform.apple
                          ? Icons.wallet_outlined
                          : Icons.account_balance_wallet_outlined,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: WmSpacing.sm),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: WmType.button.copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
