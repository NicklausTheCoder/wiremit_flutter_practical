import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens/radius.dart';

enum CameraFrameShape { document, face }

class CameraFrame extends StatelessWidget {
  const CameraFrame({
    super.key,
    required this.child,
    this.shape = CameraFrameShape.document,
    this.progress,
    this.outlineColor,
    this.semanticLabel,
  });

  final Widget child;
  final CameraFrameShape shape;
  final double? progress;
  final Color? outlineColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Semantics(
      image: true,
      label:
          semanticLabel ??
          (shape == CameraFrameShape.face
              ? 'Front camera with face guide'
              : 'Camera preview with document guide'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(WmRadius.card),
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            IgnorePointer(
              child: CustomPaint(
                painter: _FramePainter(
                  shape: shape,
                  progress: progress,
                  outline: outlineColor ?? Colors.white,
                  progressColor: c.success,
                  track: Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter({
    required this.shape,
    required this.progress,
    required this.outline,
    required this.progressColor,
    required this.track,
  });

  final CameraFrameShape shape;
  final double? progress;
  final Color outline;
  final Color progressColor;
  final Color track;

  Rect _hole(Size size) {
    if (shape == CameraFrameShape.face) {
      final w = math.min(size.width * 0.68, size.height * 0.6);
      final h = w * 1.3;
      return Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.46),
        width: w,
        height: h,
      );
    }
    final w = size.width * 0.86;
    final h = math.min(w / 1.42, size.height * 0.8);
    return Rect.fromCenter(
      center: size.center(Offset.zero),
      width: w,
      height: h,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final hole = _hole(size);
    final scrim = Paint()..color = Colors.black.withValues(alpha: 0.45);
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);

    if (shape == CameraFrameShape.face) {
      path.addOval(hole);
      canvas.drawPath(path, scrim);
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;
      canvas.drawOval(hole, stroke..color = track);
      final p = (progress ?? 0).clamp(0.0, 1.0);
      if (p > 0) {
        canvas.drawArc(
          hole,
          -math.pi / 2,
          2 * math.pi * p,
          false,
          stroke..color = progressColor,
        );
      }
      return;
    }

    path.addRRect(RRect.fromRectAndRadius(hole, const Radius.circular(12)));
    canvas.drawPath(path, scrim);

    final corner = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const len = 28.0;
    final l = hole.left, t = hole.top, r = hole.right, b = hole.bottom;
    canvas
      ..drawLine(Offset(l, t + len), Offset(l, t), corner)
      ..drawLine(Offset(l, t), Offset(l + len, t), corner)
      ..drawLine(Offset(r - len, t), Offset(r, t), corner)
      ..drawLine(Offset(r, t), Offset(r, t + len), corner)
      ..drawLine(Offset(l, b - len), Offset(l, b), corner)
      ..drawLine(Offset(l, b), Offset(l + len, b), corner)
      ..drawLine(Offset(r - len, b), Offset(r, b), corner)
      ..drawLine(Offset(r, b), Offset(r, b - len), corner);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.progress != progress ||
      old.shape != shape ||
      old.outline != outline ||
      old.progressColor != progressColor;
}
