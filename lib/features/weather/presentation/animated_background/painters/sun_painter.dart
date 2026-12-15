import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Mặt trời có quầng sáng "thở" và các tia xoay chậm.
class SunPainter extends CustomPainter {
  SunPainter({required this.time, this.strength = 1.0}) : super(repaint: time);

  final ValueListenable<double> time;
  final double strength; // 0..1, giảm khi trời có mây

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final c = Offset(size.width * 0.78, size.height * 0.14);
    final pulse = 1 + 0.06 * sin(t * 0.9);

    final glowRadius = 160.0 * pulse;
    canvas.drawCircle(
      c,
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF2A8).withAlpha((200 * strength).round()),
            const Color(0xFFFFF2A8).withAlpha(0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: glowRadius)),
    );

    final rayPaint = Paint()
      ..color = const Color(0xFFFFF2A8).withAlpha((130 * strength).round())
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var k = 0; k < 12; k++) {
      final a = t * 0.1 + k * pi / 6;
      final dir = Offset(cos(a), sin(a));
      final len = 70 + 6 * sin(t + k);
      canvas.drawLine(c + dir * 48, c + dir * len, rayPaint);
    }

    canvas.drawCircle(
      c,
      34,
      Paint()..color = const Color(0xFFFFE066).withAlpha((255 * (0.6 + 0.4 * strength)).round()),
    );
  }

  @override
  bool shouldRepaint(covariant SunPainter old) => old.strength != strength;
}
