import '../../domain/models.dart';

abstract final class Formatters {
  static const _minus = '−';
  static const _dot = '•';

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String money(Money m) {
    final negative = m.amountMinor < 0;
    final abs = m.amountMinor.abs();
    final whole = _groupThousands(abs ~/ 100);
    final cents = (abs % 100).toString().padLeft(2, '0');
    return '${negative ? _minus : ''}${m.currency} $whole.$cents';
  }

  static String signedMoney(Money m, ActivityDirection direction) {
    final sign = direction == ActivityDirection.incoming ? '+' : _minus;
    return '$sign ${money(m)}';
  }

  static String moneyForScreenReader(Money m) {
    final abs = m.amountMinor.abs();
    final dollars = abs ~/ 100;
    final cents = abs % 100;
    final prefix = m.amountMinor < 0 ? 'minus ' : '';
    return '$prefix$dollars ${m.currency} and $cents cents';
  }

  static String hiddenMoney(String currency) => '$currency ${_dot * 6}';

  static String maskedCard(String last4) => '${_dot * 4} $last4';

  static String maskedCardFull(String last4) =>
      '${_dot * 4} ${_dot * 4} ${_dot * 4} $last4';

  static String cardNumber(String digits) {
    final clean = digits.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (var i = 0; i < clean.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(clean[i]);
    }
    return buffer.toString();
  }

  static String expiry(int month, int year) =>
      '${_two(month)}/${_two(year % 100)}';

  static String activityDate(DateTime date, {required DateTime now}) {
    final day = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final time = '${_two(date.hour)}:${_two(date.minute)}';

    if (day == today) return 'Today, $time';
    if (day == yesterday) return 'Yesterday, $time';
    final dayMonth = '${date.day} ${_months[date.month - 1]}';
    return date.year == now.year ? dayMonth : '$dayMonth ${date.year}';
  }

  static String countdown(Duration d) {
    final s = d.inSeconds < 0 ? 0 : d.inSeconds;
    return '${s ~/ 60}:${_two(s % 60)}';
  }

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _groupThousands(int n) {
    final s = n.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }
}
