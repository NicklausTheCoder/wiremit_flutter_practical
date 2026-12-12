import 'models.dart';

abstract interface class DashboardRepository {
  Future<DashboardData> load();
}

class DashboardLoadException implements Exception {
  const DashboardLoadException(this.message);
  final String message;

  @override
  String toString() => 'DashboardLoadException: $message';
}
