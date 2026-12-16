import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wiremit_app/core/providers.dart';
import 'package:wiremit_app/core/storage/key_value_store.dart';
import 'package:wiremit_app/data/data_providers.dart';
import 'package:wiremit_app/domain/models.dart';
import 'package:wiremit_app/domain/repositories.dart';
import 'package:wm_ui/wm_ui.dart';

DashboardData sampleDashboard({
  WalletStatus walletStatus = WalletStatus.notAdded,
  List<Activity>? activity,
}) => DashboardData(
  customer: const Customer(
    id: 'cus_001',
    firstName: 'Rudo',
    lastName: 'Moyo',
    maskedPhone: '+263 77 *** 4567',
  ),
  balance: const Money(124050, 'USD'),
  card: PaymentCard(
    id: 'card_001',
    brand: CardBrand.visa,
    last4: '4417',
    expiryMonth: 8,
    expiryYear: 2029,
    holderName: 'RUDO MOYO',
    status: CardStatus.active,
    walletStatus: walletStatus,
    eligibleForWallet: true,
  ),
  identityStatus: IdentityStatus.notStarted,
  activity:
      activity ??
      [
        Activity(
          id: 'a1',
          title: 'Tariro M.',
          category: ActivityCategory.transfer,
          direction: ActivityDirection.outgoing,
          amount: const Money(10000, 'USD'),
          status: ActivityStatus.pending,
          date: DateTime(2026, 12, 15, 8, 12),
        ),
      ],
  updatedAt: DateTime.now(),
);

class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository({this.fail = false, DashboardData? data})
    : data = data ?? sampleDashboard();

  bool fail;
  DashboardData data;
  int calls = 0;

  @override
  Future<DashboardData> load() async {
    calls++;
    if (fail) throw const DashboardLoadException('test failure');
    return data;
  }
}

class FakeWalletRepository implements WalletRepository {
  FakeWalletRepository({this.notEligible = false});

  bool notEligible;
  int verifyCalls = 0;

  @override
  Future<void> sendCode(String cardId) async {
    if (notEligible) throw const CardNotEligibleException();
  }

  @override
  Future<bool> verifyCode(String cardId, String code) async {
    verifyCalls++;
    return code != '000000';
  }

  @override
  Future<WalletStatus> provision(
    String cardId,
    WalletProvider provider,
  ) async => provider == WalletProvider.apple
      ? WalletStatus.inAppleWallet
      : WalletStatus.inGoogleWallet;
}

Widget testApp(
  Widget child, {
  DashboardRepository? dashboard,
  WalletRepository? wallet,
  Brightness brightness = Brightness.light,
}) {
  return ProviderScope(
    overrides: [
      keyValueStoreProvider.overrideWithValue(InMemoryKeyValueStore()),
      dashboardRepositoryProvider.overrideWithValue(
        dashboard ?? FakeDashboardRepository(),
      ),
      if (wallet != null) walletRepositoryProvider.overrideWithValue(wallet),
    ],
    child: MaterialApp(
      theme: brightness == Brightness.light ? WmTheme.light : WmTheme.dark,
      home: child,
    ),
  );
}
