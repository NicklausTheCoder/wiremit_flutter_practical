import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

abstract final class SampleImages {
  static Future<Uint8List> document() => _render(640, 440, (canvas, size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE8ECF4),
    );
    canvas.drawRect(
      const Rect.fromLTWH(32, 32, 576, 56),
      Paint()..color = const Color(0xFF1F3B73),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(40, 120, 160, 200),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFB8C2D6),
    );
    final line = Paint()..color = const Color(0xFF8A96AD);
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(232, 130.0 + i * 36, 320 - i * 30, 14),
        line,
      );
    }
    canvas.drawRect(
      const Rect.fromLTWH(40, 360, 560, 14),
      Paint()..color = const Color(0xFF5F6B82),
    );
  });

  static Future<Uint8List> selfie() => _render(480, 640, (canvas, size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFDCE3EE),
    );
    final skin = Paint()..color = const Color(0xFF8D5B3D);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(240, 280), width: 220, height: 280),
      skin,
    );
    canvas.drawRect(const Rect.fromLTWH(90, 470, 300, 170), skin);
  });

  static Future<Uint8List> _render(
    int width,
    int height,
    void Function(Canvas canvas, Size size) paint,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    paint(canvas, Size(width.toDouble(), height.toDouble()));
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    return data!.buffer.asUint8List();
  }
}
