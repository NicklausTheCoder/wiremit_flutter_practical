import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/data/mock/activity_generator.dart';
import 'package:wiremit_app/data/mock/mock_backend.dart';
import 'package:wiremit_app/domain/models.dart';
import 'package:wiremit_app/domain/repositories.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('generateActivity', () {
    test('produces 1,000 items by default', () {
      expect(generateActivity(), hasLength(1000));
    });

    test('is deterministic for the same seed', () {
      final a = generateActivity(seed: 7);
      final b = generateActivity(seed: 7);
      expect(a.map((e) => e.title), b.map((e) => e.title));
      expect(a.map((e) => e.amount), b.map((e) => e.amount));
    });

    test('is sorted newest first', () {
      final items = generateActivity();
      for (var i = 1; i < items.length; i++) {
        expect(items[i].date.isBefore(items[i - 1].date), isTrue);
      }
    });
  });

  group('MockDashboardRepository', () {
    MockDashboardRepository repo({bool fail = false, MockBackend? backend}) =>
        MockDashboardRepository(
          bundle: rootBundle,
          shouldFail: () => fail,
          backend: backend,
          delay: Duration.zero,
        );

    test('maps the bundled JSON to domain models', () async {
      final data = await repo().load();

      expect(data.customer.fullName, 'Rudo Moyo');
      expect(data.balance, const Money(124050, 'USD'));
      expect(data.card.last4, '4417');
      expect(data.card.expiryMonth, 8);
      expect(data.card.expiryYear, 2029);
      expect(data.card.walletStatus, WalletStatus.notAdded);
      expect(data.identityStatus, IdentityStatus.notStarted);
      expect(data.activity, hasLength(1000));
    });

    test('reflects changes made by the wallet and identity flows', () async {
      final backend = MockBackend()
        ..walletStatus = WalletStatus.inGoogleWallet
        ..identityStatus = IdentityStatus.inReview;

      final data = await repo(backend: backend).load();

      expect(data.card.walletStatus, WalletStatus.inGoogleWallet);
      expect(data.identityStatus, IdentityStatus.inReview);
    });

    test('throws when the debug failure switch is on', () {
      expect(repo(fail: true).load(), throwsA(isA<DashboardLoadException>()));
    });
  });

  group('MockWalletRepository', () {
    test('rejects 000000 and accepts other codes', () async {
      final wallet = MockWalletRepository(
        backend: MockBackend(),
        notEligible: () => false,
        delay: Duration.zero,
        provisionDelay: Duration.zero,
      );
      expect(await wallet.verifyCode('card_001', '000000'), isFalse);
      expect(await wallet.verifyCode('card_001', '123456'), isTrue);
    });

    test('throws when the card is not eligible', () {
      final wallet = MockWalletRepository(
        backend: MockBackend(),
        notEligible: () => true,
        delay: Duration.zero,
      );
      expect(
        wallet.sendCode('card_001'),
        throwsA(isA<CardNotEligibleException>()),
      );
    });
  });
}
