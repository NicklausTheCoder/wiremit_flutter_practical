import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../domain/models.dart';

class DashboardController extends AsyncNotifier<DashboardData> {
  @override
  Future<DashboardData> build() => ref.read(dashboardRepositoryProvider).load();

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(dashboardRepositoryProvider).load(),
    );
  }

  Future<bool> refresh() async {
    final next = await AsyncValue.guard(
      () => ref.read(dashboardRepositoryProvider).load(),
    );
    if (next.hasError && state.hasValue) return false;
    state = next;
    return !next.hasError;
  }

  void setWalletStatus(WalletStatus status) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(card: current.card.copyWith(walletStatus: status)),
    );
  }

  void setIdentityStatus(IdentityStatus status) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(identityStatus: status));
  }

  void setCardStatus(CardStatus status) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(card: current.card.copyWith(status: status)),
    );
  }
}

final dashboardControllerProvider =
    AsyncNotifierProvider<DashboardController, DashboardData>(
      DashboardController.new,
    );
