class Money {
  const Money(this.amountMinor, this.currency);

  final int amountMinor;
  final String currency;

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.amountMinor == amountMinor &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(amountMinor, currency);

  @override
  String toString() => 'Money($amountMinor $currency)';
}

class Customer {
  const Customer({
    required this.id,
    required this.firstName,
    required this.lastName,
  });

  final String id;
  final String firstName;
  final String lastName;

  String get fullName => '$firstName $lastName';
}

enum CardBrand { visa }

enum WalletStatus { notAdded, inAppleWallet, inGoogleWallet }

enum IdentityStatus { notStarted, inReview, verified }

class PaymentCard {
  const PaymentCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
    required this.holderName,
    required this.walletStatus,
    required this.eligibleForWallet,
  });

  final String id;
  final CardBrand brand;
  final String last4;
  final int expiryMonth;
  final int expiryYear;
  final String holderName;
  final WalletStatus walletStatus;
  final bool eligibleForWallet;

  bool get isInWallet => walletStatus != WalletStatus.notAdded;

  PaymentCard copyWith({WalletStatus? walletStatus}) => PaymentCard(
    id: id,
    brand: brand,
    last4: last4,
    expiryMonth: expiryMonth,
    expiryYear: expiryYear,
    holderName: holderName,
    walletStatus: walletStatus ?? this.walletStatus,
    eligibleForWallet: eligibleForWallet,
  );
}

enum ActivityCategory {
  transfer,
  airtime,
  utilities,
  schoolFees,
  cardPayment,
  topUp,
}

enum ActivityDirection { incoming, outgoing }

enum ActivityStatus { pending, paid, failed, cancelled }

class Activity {
  const Activity({
    required this.id,
    required this.title,
    required this.category,
    required this.direction,
    required this.amount,
    required this.status,
    required this.date,
  });

  final String id;
  final String title;
  final ActivityCategory category;
  final ActivityDirection direction;
  final Money amount;
  final ActivityStatus status;
  final DateTime date;
}

class DashboardData {
  const DashboardData({
    required this.customer,
    required this.balance,
    required this.card,
    required this.identityStatus,
    required this.activity,
  });

  final Customer customer;
  final Money balance;
  final PaymentCard card;
  final IdentityStatus identityStatus;
  final List<Activity> activity;
}
