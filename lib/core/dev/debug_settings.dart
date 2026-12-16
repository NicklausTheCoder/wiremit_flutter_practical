import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/liveness.dart';

class DebugSettings {
  const DebugSettings({
    this.failDashboard = false,
    this.liveness = LivenessFailMode.none,
    this.cardNotEligible = false,
  });

  final bool failDashboard;
  final LivenessFailMode liveness;
  final bool cardNotEligible;

  DebugSettings copyWith({
    bool? failDashboard,
    LivenessFailMode? liveness,
    bool? cardNotEligible,
  }) => DebugSettings(
    failDashboard: failDashboard ?? this.failDashboard,
    liveness: liveness ?? this.liveness,
    cardNotEligible: cardNotEligible ?? this.cardNotEligible,
  );
}

class DebugSettingsController extends Notifier<DebugSettings> {
  @override
  DebugSettings build() => const DebugSettings();

  void setFailDashboard(bool value) =>
      state = state.copyWith(failDashboard: value);

  void setLiveness(LivenessFailMode mode) =>
      state = state.copyWith(liveness: mode);

  void setCardNotEligible(bool value) =>
      state = state.copyWith(cardNotEligible: value);
}

final debugSettingsProvider =
    NotifierProvider<DebugSettingsController, DebugSettings>(
      DebugSettingsController.new,
    );
