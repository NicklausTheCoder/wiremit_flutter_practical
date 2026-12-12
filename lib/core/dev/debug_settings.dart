import 'package:flutter_riverpod/flutter_riverpod.dart';

class DebugSettings {
  const DebugSettings({this.failDashboard = false, this.failLiveness = false});

  final bool failDashboard;
  final bool failLiveness;

  DebugSettings copyWith({bool? failDashboard, bool? failLiveness}) =>
      DebugSettings(
        failDashboard: failDashboard ?? this.failDashboard,
        failLiveness: failLiveness ?? this.failLiveness,
      );
}

class DebugSettingsController extends Notifier<DebugSettings> {
  @override
  DebugSettings build() => const DebugSettings();

  void setFailDashboard(bool value) =>
      state = state.copyWith(failDashboard: value);

  void setFailLiveness(bool value) =>
      state = state.copyWith(failLiveness: value);
}

final debugSettingsProvider =
    NotifierProvider<DebugSettingsController, DebugSettings>(
      DebugSettingsController.new,
    );
