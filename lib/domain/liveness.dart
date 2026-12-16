import 'dart:math';

enum LivenessCheck { lookStraight, blink, turnLeft, turnRight, smile }

enum LivenessStatus { inProgress, passed, failed, timedOut }

enum PoseSignal { none, holding, wrongPose }

enum LivenessFailMode { none, wrongPose, timeout }

abstract interface class PoseDetector {
  PoseSignal signal(LivenessCheck check, Duration sinceCheckStarted);
}

class SimulatedPoseDetector implements PoseDetector {
  const SimulatedPoseDetector({
    this.mode = LivenessFailMode.none,
    this.reactionTime = const Duration(milliseconds: 700),
  });

  final LivenessFailMode mode;
  final Duration reactionTime;

  @override
  PoseSignal signal(LivenessCheck check, Duration sinceCheckStarted) {
    if (mode == LivenessFailMode.timeout) return PoseSignal.none;
    if (sinceCheckStarted < reactionTime) return PoseSignal.none;
    if (mode == LivenessFailMode.wrongPose) return PoseSignal.wrongPose;
    return PoseSignal.holding;
  }
}

class LivenessSession {
  LivenessSession({
    required this.checks,
    required this.detector,
    this.holdDuration = const Duration(milliseconds: 1500),
    this.timeout = const Duration(seconds: 8),
  }) : assert(checks.isNotEmpty);

  static List<LivenessCheck> randomChecks({Random? random, int count = 4}) {
    final all = [...LivenessCheck.values]..shuffle(random ?? Random());
    return all.take(count).toList(growable: false);
  }

  final List<LivenessCheck> checks;
  final PoseDetector detector;
  final Duration holdDuration;
  final Duration timeout;

  int _index = 0;
  Duration _sinceStart = Duration.zero;
  Duration _held = Duration.zero;
  LivenessStatus _status = LivenessStatus.inProgress;

  LivenessStatus get status => _status;
  int get completed => _index;
  LivenessCheck get current => checks[min(_index, checks.length - 1)];

  double get checkProgress => _status == LivenessStatus.passed
      ? 1
      : (_held.inMicroseconds / holdDuration.inMicroseconds).clamp(0.0, 1.0);

  double get overallProgress => _status == LivenessStatus.passed
      ? 1
      : (_index + checkProgress) / checks.length;

  Duration get timeLeft {
    final left = timeout - _sinceStart;
    return left.isNegative ? Duration.zero : left;
  }

  bool advance(Duration elapsed) {
    if (_status != LivenessStatus.inProgress) return false;
    _sinceStart += elapsed;

    switch (detector.signal(current, _sinceStart)) {
      case PoseSignal.wrongPose:
        _status = LivenessStatus.failed;
        return false;
      case PoseSignal.holding:
        _held += elapsed;
      case PoseSignal.none:
        _held = Duration.zero;
    }

    if (_held >= holdDuration) {
      _index++;
      _sinceStart = Duration.zero;
      _held = Duration.zero;
      if (_index >= checks.length) _status = LivenessStatus.passed;
      return true;
    }

    if (_sinceStart >= timeout) _status = LivenessStatus.timedOut;
    return false;
  }
}
