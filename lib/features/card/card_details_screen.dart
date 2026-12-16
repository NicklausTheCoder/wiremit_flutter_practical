import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatting/formatters.dart';
import '../../core/navigation/routes.dart';
import '../../core/platform/secure_screen.dart';
import '../../domain/models.dart';
import '../dashboard/dashboard_controller.dart';
import '../shared/activity_row.dart';
import '../shared/presenters.dart';
import '../wallet/add_to_wallet_screen.dart';
import 'card_reveal_controller.dart';

class CardDetailsScreen extends ConsumerStatefulWidget {
  const CardDetailsScreen({super.key});

  @override
  ConsumerState<CardDetailsScreen> createState() => _CardDetailsScreenState();
}

class _CardDetailsScreenState extends ConsumerState<CardDetailsScreen> {
  bool _contactless = true;
  bool _online = true;

  Future<void> _toggleDetails(PaymentCard card) async {
    final reveal = ref.read(cardRevealProvider.notifier);
    if (ref.read(cardRevealProvider).revealed) {
      reveal.hide();
      return;
    }
    final outcome = await reveal.reveal(card.id);
    if (!mounted) return;
    final message = switch (outcome) {
      RevealOutcome.shown => null,
      RevealOutcome.shownWithoutLock =>
        'No screen lock on this device. Shown because this is a debug build.',
      RevealOutcome.cancelled =>
        'Details stay hidden until you confirm it\'s you.',
      RevealOutcome.unavailable =>
        'Set up a screen lock on this phone to see your card details.',
    };
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _toggleFreeze(PaymentCard card) {
    final frozen = card.status == CardStatus.frozen;
    ref
        .read(dashboardControllerProvider.notifier)
        .setCardStatus(frozen ? CardStatus.active : CardStatus.frozen);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(frozen ? 'Card unfrozen' : 'Card frozen')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardControllerProvider);
    final reveal = ref.watch(cardRevealProvider);

    return PrivacyShield(
      enabled: reveal.revealed,
      onBackgrounded: () => ref.read(cardRevealProvider.notifier).hide(),
      cover: const _PrivacyCover(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Your card')),
        body: state.when(
          skipLoadingOnRefresh: true,
          loading: () => const Padding(
            padding: EdgeInsets.all(WmSpacing.screen),
            child: Skeleton(height: 188, radius: WmRadius.card),
          ),
          error: (_, __) => ErrorState(
            title: 'We couldn\'t load your card',
            message: 'Check your connection and try again.',
            onRetry: ref.read(dashboardControllerProvider.notifier).retry,
          ),
          data: (data) => _body(context, data, reveal),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    DashboardData data,
    CardRevealState reveal,
  ) {
    final c = context.wm;
    final card = data.card;
    final secrets = reveal.secrets;
    final provider = WalletProviderView.of(context);
    final frozen = card.status == CardStatus.frozen;
    final expiry = Formatters.expiry(card.expiryMonth, card.expiryYear);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        WmSpacing.screen,
        WmSpacing.sm,
        WmSpacing.screen,
        WmSpacing.xl,
      ),
      children: [
        CardTile(
          number: secrets == null
              ? Formatters.maskedCardFull(card.last4)
              : Formatters.cardNumber(secrets.number),
          cvv: secrets?.cvv,
          holder: card.holderName,
          expiry: expiry,
          badge: card.isInWallet ? card.walletStatus.label : null,
          semanticLabel: secrets == null
              ? 'Wiremit Visa ending ${card.last4}, expires $expiry'
              : 'Card details shown. Number ${secrets.number.split('').join(' ')}, '
                    'expires $expiry, security code ${secrets.cvv.split('').join(' ')}',
        ),
        if (reveal.revealed) ...[
          const SizedBox(height: WmSpacing.sm),
          Semantics(
            liveRegion: reveal.secondsLeft % 10 == 0,
            child: Text(
              'Hiding in ${Formatters.countdown(Duration(seconds: reveal.secondsLeft))}',
              textAlign: TextAlign.center,
              style: WmType.caption.copyWith(color: c.textSecondary),
            ),
          ),
        ],
        const SizedBox(height: WmSpacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RoundAction(
              icon: frozen ? Icons.lock_open_outlined : Icons.ac_unit_outlined,
              label: frozen ? 'Unfreeze' : 'Freeze',
              onTap: () => _toggleFreeze(card),
            ),
            _RoundAction(
              icon: reveal.revealed
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              label: reveal.revealed ? 'Hide details' : 'Show details',
              onTap: () => _toggleDetails(card),
            ),
            _RoundAction(
              icon: Icons.tune_outlined,
              label: 'Limits',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Spending limits are coming soon.'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: WmSpacing.xl),
        _WalletSection(card: card, provider: provider),
        const SizedBox(height: WmSpacing.xl),
        Semantics(
          header: true,
          child: Text(
            'CARD',
            style: WmType.caption.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: WmSpacing.sm),
        _SettingRow(
          label: 'Status',
          trailing: StatusChip(
            label: frozen ? 'Frozen' : 'Active',
            tone: frozen ? WmTone.neutral : WmTone.success,
          ),
        ),
        _SettingRow(
          label: 'Contactless payments',
          trailing: Switch(
            value: _contactless,
            onChanged: frozen ? null : (v) => setState(() => _contactless = v),
          ),
          semanticsToggle: true,
        ),
        _SettingRow(
          label: 'Online payments',
          trailing: Switch(
            value: _online,
            onChanged: frozen ? null : (v) => setState(() => _online = v),
          ),
          semanticsToggle: true,
        ),
      ],
    );
  }
}

class _WalletSection extends StatelessWidget {
  const _WalletSection({required this.card, required this.provider});

  final PaymentCard card;
  final WalletProvider provider;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;

    if (card.isInWallet) {
      return Container(
        padding: const EdgeInsets.all(WmSpacing.lg),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(WmRadius.card),
          border: Border.all(color: c.border.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline, color: c.success),
            const SizedBox(width: WmSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.walletStatus.label,
                    style: WmType.body.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Ready to tap and pay with your phone.',
                    style: WmType.caption.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final other = provider == WalletProvider.google
        ? 'On iPhone: Add to Apple Wallet'
        : 'On Android: Add to Google Wallet';

    return Column(
      children: [
        WalletButton(
          platform: provider.platform,
          onPressed: card.status == CardStatus.frozen
              ? null
              : () => Navigator.of(context).push(
                  wmRoute(
                    context,
                    (_) => AddToWalletScreen(provider: provider),
                  ),
                ),
        ),
        const SizedBox(height: WmSpacing.sm),
        Text(
          card.status == CardStatus.frozen
              ? 'Unfreeze your card to add it to a wallet.'
              : other,
          textAlign: TextAlign.center,
          style: WmType.caption.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(WmRadius.card),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: WmSpacing.xs),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.surface,
                    border: Border.all(color: c.border.withValues(alpha: 0.5)),
                  ),
                  child: Icon(icon, color: c.primary),
                ),
                const SizedBox(height: WmSpacing.xs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: WmType.caption.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.trailing,
    this.semanticsToggle = false,
  });

  final String label;
  final Widget trailing;
  final bool semanticsToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: WmType.body.copyWith(color: c.textPrimary),
            ),
          ),
          trailing,
        ],
      ),
    );
    return semanticsToggle ? MergeSemantics(child: row) : row;
  }
}

class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover();

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return ColoredBox(
      color: c.background,
      child: Center(
        child: Icon(Icons.lock_outline, size: 48, color: c.textSecondary),
      ),
    );
  }
}
