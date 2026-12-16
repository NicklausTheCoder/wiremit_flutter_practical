import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatting/formatters.dart';
import '../../core/navigation/routes.dart';
import '../../domain/models.dart';
import '../dashboard/dashboard_controller.dart';
import '../shared/presenters.dart';
import 'wallet_flow_controller.dart';
import 'wallet_result_screens.dart';

class AddToWalletScreen extends ConsumerStatefulWidget {
  const AddToWalletScreen({super.key, required this.provider});

  final WalletProvider provider;

  @override
  ConsumerState<AddToWalletScreen> createState() => _AddToWalletScreenState();
}

class _AddToWalletScreenState extends ConsumerState<AddToWalletScreen> {
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final ok = await ref
        .read(walletFlowProvider(widget.provider).notifier)
        .submit(_code.text);
    if (!ok && mounted) _code.clear();
  }

  void _showTerms() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _TermsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final flow = walletFlowProvider(provider);
    final state = ref.watch(flow);
    final notifier = ref.read(flow.notifier);
    final card = ref.watch(dashboardControllerProvider).valueOrNull;
    final c = context.wm;

    ref.listen(flow, (previous, next) {
      if (previous?.step == next.step) return;
      if (next.step == WalletStep.added) {
        Navigator.of(context).pushReplacement(
          wmRoute(context, (_) => CardAddedScreen(provider: provider)),
        );
      } else if (next.step == WalletStep.failed) {
        Navigator.of(context).pushReplacement(
          wmRoute(
            context,
            (_) => WalletFailedScreen(
              failure: next.failure ?? WalletFailure.unknown,
            ),
          ),
        );
      }
    });

    if (state.step == WalletStep.adding) {
      return Scaffold(body: _AddingProgress(provider: provider));
    }

    final editable = state.step == WalletStep.enterCode;
    final last4 = card?.card.last4 ?? '';
    final expiry = card == null
        ? ''
        : Formatters.expiry(card.card.expiryMonth, card.card.expiryYear);

    return Scaffold(
      appBar: AppBar(title: Text('Add to ${provider.displayName}')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(WmSpacing.screen),
                children: [
                  Container(
                    padding: const EdgeInsets.all(WmSpacing.md),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(WmRadius.card),
                      border: Border.all(
                        color: c.border.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        const CardThumbnail(),
                        const SizedBox(width: WmSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Wiremit Visa ${Formatters.maskedCard(last4)}',
                                style: WmType.body.copyWith(
                                  color: c.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${card?.customer.fullName ?? ''} · Expires $expiry',
                                style: WmType.caption.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: WmSpacing.xl),
                  Semantics(
                    header: true,
                    child: Text(
                      'Confirm it\'s you',
                      style: WmType.title.copyWith(color: c.textPrimary),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.xs),
                  Text(
                    state.step == WalletStep.sendingCode
                        ? 'Sending a 6-digit code to your phone…'
                        : 'We sent a 6-digit code to '
                              '${card?.customer.maskedPhone ?? 'your phone'}.',
                    style: WmType.caption.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: WmSpacing.lg),
                  CodeInput(
                    controller: _code,
                    label: 'Verification code',
                    enabled: editable,
                    autofocus: true,
                    errorText: state.codeError,
                    onChanged: (_) {
                      if (state.codeError != null) notifier.clearError();
                    },
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  Center(
                    child: state.resendIn > 0 || !editable
                        ? Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: WmSpacing.md,
                            ),
                            child: Text(
                              state.resendIn > 0
                                  ? 'Resend code in '
                                        '${Formatters.countdown(Duration(seconds: state.resendIn))}'
                                  : ' ',
                              style: WmType.caption.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          )
                        : WmButton.text(
                            label: 'Resend code',
                            onPressed: notifier.sendCode,
                          ),
                  ),
                  const SizedBox(height: WmSpacing.md),
                  MergeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: state.termsAccepted,
                          onChanged: editable
                              ? (v) => notifier.setTermsAccepted(v ?? false)
                              : null,
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: WmSpacing.md),
                            child: Text(
                              'I agree to the card terms for digital wallets',
                              style: WmType.caption.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: WmButton.text(
                      label: 'Read the terms',
                      onPressed: _showTerms,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WmSpacing.screen,
                WmSpacing.sm,
                WmSpacing.screen,
                WmSpacing.lg,
              ),
              child: Column(
                children: [
                  WmButton(
                    label: 'Verify and add card',
                    loading: state.step == WalletStep.verifying,
                    onPressed: notifier.canSubmit(_code.text) ? _submit : null,
                  ),
                  const SizedBox(height: WmSpacing.xs),
                  WmButton.text(
                    label: 'Cancel',
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddingProgress extends StatelessWidget {
  const _AddingProgress({required this.provider});

  final WalletProvider provider;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 56,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: c.primary,
                  semanticsLabel: 'Adding card',
                ),
              ),
              const SizedBox(height: WmSpacing.xl),
              Semantics(
                liveRegion: true,
                child: Text(
                  'Adding your card to ${provider.displayName}',
                  textAlign: TextAlign.center,
                  style: WmType.title.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: WmSpacing.sm),
              Text(
                'This takes a few seconds. Keep the app open.',
                textAlign: TextAlign.center,
                style: WmType.body.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TermsSheet extends StatelessWidget {
  const _TermsSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    const points = [
      'Your card number is replaced by a device-only number. Merchants never see your real card number.',
      'Payments made with your phone follow the same limits and protections as your physical card.',
      'You can remove the card from the wallet at any time from this app or the wallet app.',
      'If your phone is lost, freeze your card in Wiremit straight away.',
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          WmSpacing.screen,
          0,
          WmSpacing.screen,
          WmSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Card terms for digital wallets',
              style: WmType.title.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: WmSpacing.md),
            for (final p in points)
              Padding(
                padding: const EdgeInsets.only(bottom: WmSpacing.sm),
                child: Text(
                  '•  $p',
                  style: WmType.body.copyWith(color: c.textPrimary),
                ),
              ),
            const SizedBox(height: WmSpacing.md),
            WmButton(
              label: 'Close',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
