import 'dart:math';

import '../../domain/models.dart';

List<Activity> generateActivity({
  int count = 1000,
  int seed = 42,
  DateTime? anchor,
}) {
  final rng = Random(seed);
  var date = anchor ?? DateTime(2026, 12, 15, 18);

  return List.generate(count, (i) {
    date = date.subtract(Duration(minutes: 30 + rng.nextInt(570)));
    final template = _templates[rng.nextInt(_templates.length)];
    final cents =
        template.minCents +
        rng.nextInt(template.maxCents - template.minCents + 1);

    return Activity(
      id: 'act_${i.toString().padLeft(4, '0')}',
      title: template.title(rng),
      category: template.category,
      direction: template.direction,
      amount: Money(cents, 'USD'),
      status: _status(rng, i),
      date: date,
    );
  }, growable: false);
}

ActivityStatus _status(Random rng, int index) {
  final roll = rng.nextInt(100);
  if (index < 3 && roll < 50) return ActivityStatus.pending;
  if (roll < 80) return ActivityStatus.paid;
  if (roll < 90) return ActivityStatus.pending;
  if (roll < 96) return ActivityStatus.failed;
  return ActivityStatus.cancelled;
}

const _firstNames = [
  'Tendai',
  'Chipo',
  'Farai',
  'Nyasha',
  'Tatenda',
  'Rumbi',
  'Tinashe',
  'Kuda',
  'Rutendo',
  'Tariro',
];

const _lastNames = [
  'Moyo',
  'Ncube',
  'Dube',
  'Chikwanha',
  'Mutasa',
  'Sibanda',
  'Mhlanga',
  'Chirwa',
  'Banda',
  'Zhou',
];

String _person(Random rng) =>
    '${_firstNames[rng.nextInt(_firstNames.length)]} '
    '${_lastNames[rng.nextInt(_lastNames.length)][0]}.';

class _Template {
  const _Template(
    this.category,
    this.direction,
    this.minCents,
    this.maxCents,
    this.title,
  );

  final ActivityCategory category;
  final ActivityDirection direction;
  final int minCents;
  final int maxCents;
  final String Function(Random rng) title;
}

const _shops = ['Groceries', 'Pharmacy', 'Fuel', 'Online store'];

final _templates = <_Template>[
  _Template(
    ActivityCategory.transfer,
    ActivityDirection.outgoing,
    2000,
    50000,
    _person,
  ),
  _Template(
    ActivityCategory.transfer,
    ActivityDirection.outgoing,
    2000,
    30000,
    _person,
  ),
  _Template(
    ActivityCategory.airtime,
    ActivityDirection.outgoing,
    100,
    2000,
    (rng) => 'Airtime, ${_person(rng)}',
  ),
  _Template(
    ActivityCategory.utilities,
    ActivityDirection.outgoing,
    1000,
    8000,
    (_) => 'ZESA tokens',
  ),
  _Template(
    ActivityCategory.schoolFees,
    ActivityDirection.outgoing,
    15000,
    80000,
    (_) => 'School fees',
  ),
  _Template(
    ActivityCategory.cardPayment,
    ActivityDirection.outgoing,
    300,
    15000,
    (rng) => _shops[rng.nextInt(_shops.length)],
  ),
  _Template(
    ActivityCategory.topUp,
    ActivityDirection.incoming,
    5000,
    100000,
    (_) => 'Wallet top-up',
  ),
];
