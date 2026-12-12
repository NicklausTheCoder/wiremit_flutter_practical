import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/dashboard_repository.dart';
import '../../domain/models.dart';
import '../dto/dashboard_dto.dart';
import 'activity_generator.dart';

class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    required AssetBundle bundle,
    required bool Function() shouldFail,
    this.delay = const Duration(milliseconds: 1200),
  }) : _bundle = bundle,
       _shouldFail = shouldFail;

  static const assetPath = 'assets/mock/dashboard.json';

  final AssetBundle _bundle;
  final bool Function() _shouldFail;
  final Duration delay;

  List<Activity>? _activity;

  @override
  Future<DashboardData> load() async {
    await Future<void>.delayed(delay);
    if (_shouldFail()) {
      throw const DashboardLoadException('Simulated network failure');
    }
    final raw = await _bundle.loadString(assetPath);
    final dto = DashboardDto.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return dto.toDomain(activity: _activity ??= generateActivity());
  }
}
