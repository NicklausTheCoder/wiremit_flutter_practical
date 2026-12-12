import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/data/mock/activity_generator.dart';
import 'package:wiremit_app/data/mock/mock_dashboard_repository.dart';
import 'package:wiremit_app/domain/dashboard_repository.dart';
import 'package:wiremit_app/domain/models.dart';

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
    test('maps the bundled JSON to domain models', () async {
      final repo = MockDashboardRepository(
        bundle: rootBundle,
        shouldFail: () => false,
        delay: Duration.zero,
      );

      final data = await repo.load();

      expect(data.customer.fullName, 'Rudo Moyo');
      expect(data.balance, const Money(124050, 'USD'));
      expect(data.card.last4, '4417');
      expect(data.card.expiryMonth, 8);
      expect(data.card.expiryYear, 2029);
      expect(data.card.walletStatus, WalletStatus.notAdded);
      expect(data.identityStatus, IdentityStatus.notStarted);
      expect(data.activity, hasLength(1000));
    });

    test('throws when the debug failure switch is on', () {
      final repo = MockDashboardRepository(
        bundle: rootBundle,
        shouldFail: () => true,
        delay: Duration.zero,
      );

      expect(repo.load(), throwsA(isA<DashboardLoadException>()));
    });
  });
}
