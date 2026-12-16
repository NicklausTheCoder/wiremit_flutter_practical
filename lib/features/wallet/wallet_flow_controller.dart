import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/validation/validators.dart';
import '../../data/data_providers.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';
import '../dashboard/dashboard_controller.dart';

enum WalletStep { sendingCode, enterCode, verifying, adding, added, failed }

enum WalletFailure { notEligible, tooManyAttempts, unknown }

class WalletFlowState {
  const WalletFlowState({
    this.step = WalletStep.sendingCode,
    this.attemptsLeft = WalletFlowController.maxAttempts,
    this.resendIn = 0,
    this.termsAccepted = false,
    this.codeError,
    this.failure,
  });

  final WalletStep step;
  final int attemptsLeft;
  final int resendIn;
  final bool termsAccepted;
  final String? codeError;
  final WalletFailure? failure;

  WalletFlowState copyWith({
    WalletStep? step,
    int? attemptsLeft,
    int? resendIn,
    bool? termsAccepted,
    String? codeError,
    bool clearError = false,
    WalletFailure? failure,
  }) => WalletFlowState(
    step: step ?? this.step,
    attemptsLeft: attemptsLeft ?? this.attemptsLeft,
    resendIn: resendIn ?? this.resendIn,
    termsAccepted: termsAccepted ?? this.termsAccepted,
    codeError: clearError ? null : codeError ?? this.codeError,
    failure: failure ?? this.failure,
  );
}

class WalletFlowController
    extends AutoDisposeFamilyNotifier<WalletFlowState, WalletProvider> {
  static const maxAttempts = 3;
  static const resendSeconds = 45;

  Timer? _timer;

  @override
  WalletFlowState build(WalletProvider arg) {
    ref.onDispose(() => _timer?.cancel());
    Future.microtask(sendCode);
    return const WalletFlowState();
  }

  String get _cardId =>
      ref.read(dashboardControllerProvider).valueOrNull?.card.id ?? 'card_001';

  Future<void> sendCode() async {
    state = state.copyWith(step: WalletStep.sendingCode, clearError: true);
    try {
      await ref.read(walletRepositoryProvider).sendCode(_cardId);
      state = state.copyWith(
        step: WalletStep.enterCode,
        resendIn: resendSeconds,
      );
      _startTimer();
    } on CardNotEligibleException {
      state = state.copyWith(
        step: WalletStep.failed,
        failure: WalletFailure.notEligible,
      );
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      final left = state.resendIn - 1;
      state = state.copyWith(resendIn: left < 0 ? 0 : left);
      if (left <= 0) t.cancel();
    });
  }

  void setTermsAccepted(bool value) =>
      state = state.copyWith(termsAccepted: value);

  void clearError() => state = state.copyWith(clearError: true);

  bool canSubmit(String code) =>
      state.step == WalletStep.enterCode &&
      state.termsAccepted &&
      Validators.otp(code) == null;

  Future<bool> submit(String code) async {
    final formatError = Validators.otp(code);
    if (formatError != null) {
      state = state.copyWith(codeError: formatError);
      return false;
    }
    state = state.copyWith(step: WalletStep.verifying, clearError: true);

    final ok = await ref
        .read(walletRepositoryProvider)
        .verifyCode(_cardId, code);
    if (!ok) {
      final left = state.attemptsLeft - 1;
      if (left <= 0) {
        _timer?.cancel();
        state = state.copyWith(
          step: WalletStep.failed,
          attemptsLeft: 0,
          failure: WalletFailure.tooManyAttempts,
        );
      } else {
        state = state.copyWith(
          step: WalletStep.enterCode,
          attemptsLeft: left,
          codeError:
              'That code didn\'t work. '
              '$left ${left == 1 ? 'attempt' : 'attempts'} left.',
        );
      }
      return false;
    }

    state = state.copyWith(step: WalletStep.adding);
    _timer?.cancel();
    final status = await ref
        .read(walletRepositoryProvider)
        .provision(_cardId, arg);
    ref.read(dashboardControllerProvider.notifier).setWalletStatus(status);
    state = state.copyWith(step: WalletStep.added);
    return true;
  }
}

final walletFlowProvider = NotifierProvider.autoDispose
    .family<WalletFlowController, WalletFlowState, WalletProvider>(
      WalletFlowController.new,
    );
