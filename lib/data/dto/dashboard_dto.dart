import '../../domain/models.dart';

class DashboardDto {
  const DashboardDto({
    required this.customer,
    required this.balance,
    required this.card,
    required this.identityStatus,
  });

  factory DashboardDto.fromJson(Map<String, dynamic> json) => DashboardDto(
    customer: CustomerDto.fromJson(json['customer'] as Map<String, dynamic>),
    balance: MoneyDto.fromJson(json['balance'] as Map<String, dynamic>),
    card: CardDto.fromJson(json['card'] as Map<String, dynamic>),
    identityStatus:
        (json['identity'] as Map<String, dynamic>)['status'] as String,
  );

  final CustomerDto customer;
  final MoneyDto balance;
  final CardDto card;
  final String identityStatus;

  DashboardData toDomain({required List<Activity> activity}) => DashboardData(
    customer: customer.toDomain(),
    balance: balance.toDomain(),
    card: card.toDomain(),
    identityStatus: _identityStatus(identityStatus),
    activity: activity,
  );
}

class CustomerDto {
  const CustomerDto(this.id, this.firstName, this.lastName);

  factory CustomerDto.fromJson(Map<String, dynamic> json) => CustomerDto(
    json['id'] as String,
    json['firstName'] as String,
    json['lastName'] as String,
  );

  final String id;
  final String firstName;
  final String lastName;

  Customer toDomain() =>
      Customer(id: id, firstName: firstName, lastName: lastName);
}

class MoneyDto {
  const MoneyDto(this.amountMinor, this.currency);

  factory MoneyDto.fromJson(Map<String, dynamic> json) =>
      MoneyDto(json['amountMinor'] as int, json['currency'] as String);

  final int amountMinor;
  final String currency;

  Money toDomain() => Money(amountMinor, currency);
}

class CardDto {
  const CardDto({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
    required this.holderName,
    required this.walletStatus,
    required this.eligibleForWallet,
  });

  factory CardDto.fromJson(Map<String, dynamic> json) => CardDto(
    id: json['id'] as String,
    brand: json['brand'] as String,
    last4: json['last4'] as String,
    expiryMonth: json['expiryMonth'] as int,
    expiryYear: json['expiryYear'] as int,
    holderName: json['holderName'] as String,
    walletStatus: json['walletStatus'] as String,
    eligibleForWallet: json['eligibleForWallet'] as bool,
  );

  final String id;
  final String brand;
  final String last4;
  final int expiryMonth;
  final int expiryYear;
  final String holderName;
  final String walletStatus;
  final bool eligibleForWallet;

  PaymentCard toDomain() => PaymentCard(
    id: id,
    brand: _brand(brand),
    last4: last4,
    expiryMonth: expiryMonth,
    expiryYear: expiryYear,
    holderName: holderName,
    walletStatus: _walletStatus(walletStatus),
    eligibleForWallet: eligibleForWallet,
  );
}

CardBrand _brand(String value) => switch (value) {
  'visa' => CardBrand.visa,
  _ => throw FormatException('Unknown card brand: $value'),
};

WalletStatus _walletStatus(String value) => switch (value) {
  'not_added' => WalletStatus.notAdded,
  'apple_wallet' => WalletStatus.inAppleWallet,
  'google_wallet' => WalletStatus.inGoogleWallet,
  _ => throw FormatException('Unknown wallet status: $value'),
};

IdentityStatus _identityStatus(String value) => switch (value) {
  'not_started' => IdentityStatus.notStarted,
  'in_review' => IdentityStatus.inReview,
  'verified' => IdentityStatus.verified,
  _ => throw FormatException('Unknown identity status: $value'),
};
