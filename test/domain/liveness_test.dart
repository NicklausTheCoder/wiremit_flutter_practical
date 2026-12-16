import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/domain/liveness.dart';

const _tick = Duration(milliseconds: 100);

LivenessSession _run(PoseDetector detector) {
  final session = LivenessSession(
    checks: const [
      LivenessCheck.lookStraight,
      LivenessCheck.blink,
      LivenessCheck.smile,
    ],
    detector: detector,
  );
  for (
    var i = 0;
    i < 2000 && session.status == LivenessStatus.inProgress;
    i++
  ) {
    session.advance(_tick);
  }
  return session;
}

class _FlickeringDetector implements PoseDetector {
  int calls = 0;

  @override
  PoseSignal signal(LivenessCheck check, Duration sinceCheckStarted) {
    calls++;
    return calls.isEven ? PoseSignal.holding : PoseSignal.none;
  }
}

void main() {
  test('passes when every pose is held long enough', () {
    final session = _run(const SimulatedPoseDetector());
    expect(session.status, LivenessStatus.passed);
    expect(session.completed, 3);
    expect(session.overallProgress, 1);
  });

  test('times out when no pose is detected', () {
    final session = _run(
      const SimulatedPoseDetector(mode: LivenessFailMode.timeout),
    );
    expect(session.status, LivenessStatus.timedOut);
    expect(session.completed, 0);
    expect(session.timeLeft, Duration.zero);
  });

  test('fails when the wrong pose is detected', () {
    final session = _run(
      const SimulatedPoseDetector(mode: LivenessFailMode.wrongPose),
    );
    expect(session.status, LivenessStatus.failed);
  });

  test('hold progress resets when the pose is lost', () {
    final session = _run(_FlickeringDetector());
    expect(session.status, LivenessStatus.timedOut);
  });

  test('advance does nothing once finished', () {
    final session = _run(const SimulatedPoseDetector());
    expect(session.advance(_tick), isFalse);
    expect(session.status, LivenessStatus.passed);
  });

  test('randomChecks returns distinct checks', () {
    final checks = LivenessSession.randomChecks(random: Random(1));
    expect(checks, hasLength(4));
    expect(checks.toSet(), hasLength(4));
  });
}
