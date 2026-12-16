import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/device_auth.dart';
import '../../data/data_providers.dart';
import '../../domain/models.dart';

class CardRevealState {
  const CardRevealState({this.secrets, this.secondsLeft = 0});

  final CardSecrets? secrets;
  final int secondsLeft;

  bool get revealed => secrets != null;
}

enum RevealOutcome { shown, shownWithoutLock, cancelled, unavailable }

class CardRevealController extends AutoDisposeNotifier<CardRevealState> {
  static const visibleFor = 30;

  Timer? _timer;

  @override
  CardRevealState build() {
    ref.onDispose(() => _timer?.cancel());
    return const CardRevealState();
  }

  Future<RevealOutcome> reveal(String cardId) async {
    final result = await ref
        .read(deviceAuthenticatorProvider)
        .authenticate('Confirm it\'s you to see your card details');

    if (result == DeviceAuthResult.cancelled) return RevealOutcome.cancelled;
    if (result == DeviceAuthResult.unavailable && !kDebugMode) {
      return RevealOutcome.unavailable;
    }

    final secrets = await ref
        .read(cardRepositoryProvider)
        .revealSecrets(cardId);
    state = CardRevealState(secrets: secrets, secondsLeft: visibleFor);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());

    return result == DeviceAuthResult.success
        ? RevealOutcome.shown
        : RevealOutcome.shownWithoutLock;
  }

  void _tick() {
    final left = state.secondsLeft - 1;
    if (left <= 0) {
      hide();
    } else {
      state = CardRevealState(secrets: state.secrets, secondsLeft: left);
    }
  }

  void hide() {
    _timer?.cancel();
    _timer = null;
    state = const CardRevealState();
  }
}

final cardRevealProvider =
    NotifierProvider.autoDispose<CardRevealController, CardRevealState>(
      CardRevealController.new,
    );
