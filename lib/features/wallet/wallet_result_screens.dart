import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatting/formatters.dart';
import '../../domain/models.dart';
import '../dashboard/dashboard_controller.dart';
import '../shared/presenters.dart';
import 'wallet_flow_controller.dart';

class CardAddedScreen extends ConsumerWidget {
  const CardAddedScreen({super.key, required this.provider});

  final WalletProvider provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wm;
    final data = ref.watch(dashboardControllerProvider).valueOrNull;
    final last4 = data?.card.last4 ?? '';

    return Scaffold(
      body: ResultView(
        icon: Icons.check_circle_outline,
        tone: WmTone.success,
        title: 'Card added to ${provider.displayName}',
        message:
            'Your Wiremit Visa ${Formatters.maskedCard(last4)} is ready. '
            'Hold your phone near the card reader to pay.',
        details: [
          Container(
            padding: const EdgeInsets.all(WmSpacing.md),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(WmRadius.card),
              border: Border.all(color: c.border.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                const CardThumbnail(),
                const SizedBox(width: WmSpacing.md),
                Expanded(
                  child: Text(
                    'Wiremit Visa ${Formatters.maskedCard(last4)}',
                    style: WmType.body.copyWith(color: c.textPrimary),
                  ),
                ),
                StatusChip(
                  label: provider == WalletProvider.apple
                      ? WalletStatus.inAppleWallet.label
                      : WalletStatus.inGoogleWallet.label,
                  tone: WmTone.success,
                ),
              ],
            ),
          ),
        ],
        primaryAction: WmButton(
          label: 'Done',
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
    );
  }
}

class WalletFailedScreen extends StatelessWidget {
  const WalletFailedScreen({super.key, required this.failure});

  final WalletFailure failure;

  @override
  Widget build(BuildContext context) {
    final (icon, tone, title, message) = switch (failure) {
      WalletFailure.notEligible => (
        Icons.credit_card_off_outlined,
        WmTone.warning,
        'This card can\'t be added yet',
        'Your Wiremit Visa isn\'t eligible for digital wallets right now. '
            'You can still use it online and in shops with the card itself.',
      ),
      WalletFailure.tooManyAttempts => (
        Icons.lock_clock_outlined,
        WmTone.error,
        'Too many incorrect codes',
        'For your safety we\'ve paused adding this card. '
            'Wait a few minutes and try again, or contact support.',
      ),
      WalletFailure.unknown => (
        Icons.error_outline,
        WmTone.error,
        'Something went wrong',
        'We couldn\'t add your card. Nothing was charged. Please try again.',
      ),
    };

    return Scaffold(
      body: ResultView(
        icon: icon,
        tone: tone,
        title: title,
        message: message,
        primaryAction: WmButton(
          label: 'Back to card',
          onPressed: () => Navigator.of(context).pop(),
        ),
        secondaryAction: WmButton.text(
          label: 'Contact support',
          expand: true,
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Support: +263 242 000 000')),
          ),
        ),
      ),
    );
  }
}
