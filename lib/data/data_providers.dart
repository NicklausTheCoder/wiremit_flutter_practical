import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dev/debug_settings.dart';
import '../domain/dashboard_repository.dart';
import 'mock/mock_dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => MockDashboardRepository(
    bundle: rootBundle,
    shouldFail: () => ref.read(debugSettingsProvider).failDashboard,
  ),
);
