import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/formatting/formatters.dart';
import 'package:wiremit_app/domain/models.dart';

void main() {
  group('Formatters.money', () {
    test('formats the sample balance', () {
      expect(Formatters.money(const Money(124050, 'USD')), 'USD 1,240.50');
    });

    test('pads single-digit cents', () {
      expect(Formatters.money(const Money(105, 'USD')), 'USD 1.05');
    });

    test('formats zero', () {
      expect(Formatters.money(const Money(0, 'USD')), 'USD 0.00');
    });

    test('groups thousands at the boundaries', () {
      expect(Formatters.money(const Money(99900, 'USD')), 'USD 999.00');
      expect(Formatters.money(const Money(100000, 'USD')), 'USD 1,000.00');
      expect(
        Formatters.money(const Money(123456789, 'USD')),
        'USD 1,234,567.89',
      );
    });

    test('uses a minus sign for negatives', () {
      expect(Formatters.money(const Money(-2050, 'USD')), '−USD 20.50');
    });
  });

  test('signedMoney prefixes + for incoming and minus for outgoing', () {
    const m = Money(5000, 'USD');
    expect(
      Formatters.signedMoney(m, ActivityDirection.incoming),
      '+ USD 50.00',
    );
    expect(
      Formatters.signedMoney(m, ActivityDirection.outgoing),
      '− USD 50.00',
    );
  });

  test('moneyForScreenReader spells out dollars and cents', () {
    expect(
      Formatters.moneyForScreenReader(const Money(124050, 'USD')),
      '1240 USD and 50 cents',
    );
  });

  group('card formatting', () {
    test('masks all but the last four digits', () {
      expect(Formatters.maskedCard('4417'), '•••• 4417');
    });

    test('groups a card number in fours', () {
      expect(Formatters.cardNumber('4000001234564417'), '4000 0012 3456 4417');
    });

    test('formats expiry as MM/YY', () {
      expect(Formatters.expiry(8, 2029), '08/29');
    });

    test('hides the balance', () {
      expect(Formatters.hiddenMoney('USD'), 'USD ••••••');
    });
  });

  group('Formatters.activityDate', () {
    final now = DateTime(2026, 12, 10, 18, 0);

    test('today', () {
      expect(
        Formatters.activityDate(DateTime(2026, 12, 10, 14, 5), now: now),
        'Today, 14:05',
      );
    });

    test('yesterday', () {
      expect(
        Formatters.activityDate(DateTime(2026, 12, 9, 9, 30), now: now),
        'Yesterday, 09:30',
      );
    });

    test('yesterday across a month boundary', () {
      expect(
        Formatters.activityDate(
          DateTime(2026, 11, 30, 8, 0),
          now: DateTime(2026, 12, 1, 10, 0),
        ),
        'Yesterday, 08:00',
      );
    });

    test('earlier this year', () {
      expect(
        Formatters.activityDate(DateTime(2026, 11, 12), now: now),
        '12 Nov',
      );
    });

    test('a previous year', () {
      expect(
        Formatters.activityDate(DateTime(2025, 11, 12), now: now),
        '12 Nov 2025',
      );
    });
  });

  test('countdown formats minutes and seconds', () {
    expect(Formatters.countdown(const Duration(seconds: 42)), '0:42');
    expect(Formatters.countdown(const Duration(seconds: 65)), '1:05');
    expect(Formatters.countdown(const Duration(seconds: -3)), '0:00');
  });

  test('initials uses first and last names', () {
    expect(Formatters.initials('Tariro M.'), 'TM');
    expect(Formatters.initials('Rudo'), 'R');
    expect(Formatters.initials(''), '');
  });
}
