import 'models.dart';

abstract interface class DashboardRepository {
  Future<DashboardData> load();
}

abstract interface class CardRepository {
  Future<CardSecrets> revealSecrets(String cardId);
}

abstract interface class WalletRepository {
  Future<void> sendCode(String cardId);
  Future<bool> verifyCode(String cardId, String code);
  Future<WalletStatus> provision(String cardId, WalletProvider provider);
}

abstract interface class IdentityRepository {
  Future<void> submit(IdentitySubmission submission);
}

class IdentitySubmission {
  const IdentitySubmission({
    required this.documentType,
    required this.documentRef,
    required this.selfieRef,
  });

  final DocumentType documentType;
  final String documentRef;
  final String selfieRef;
}

class DashboardLoadException implements Exception {
  const DashboardLoadException(this.message);
  final String message;

  @override
  String toString() => 'DashboardLoadException: $message';
}

class CardNotEligibleException implements Exception {
  const CardNotEligibleException();
}
