import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class _Star {
  const _Star(this.x, this.y, this.radius, this.phase, this.speed);
  final double x;
  final double y;
  final double radius;
  final double phase;
  final double speed;
}

/// Bầu trời đêm: sao nhấp nháy và (tuỳ chọn) trăng lưỡi liềm.
class StarPainter extends CustomPainter {
  StarPainter({required this.time, this.density = 1.0, this.showMoon = true})
      : super(repaint: time);

  final ValueListenable<double> time;
  final double density;
  final bool showMoon;

  static final List<_Star> _stars = List.generate(90, (i) {
    final r = Random(i * 17 + 1);
    return _Star(r.nextDouble(), r.nextDouble() * 0.7, 0.6 + r.nextDouble() * 1.4,
        r.nextDouble() * 6.28, 0.6 + r.nextDouble() * 1.6);
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final count = (_stars.length * density).round().clamp(0, _stars.length);

    for (var i = 0; i < count; i++) {
      final s = _stars[i];
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * sin(t * s.speed + s.phase));
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.radius,
        Paint()..color = Colors.white.withAlpha((twinkle * 255).round()),
      );
    }

    if (showMoon) _drawMoon(canvas, size);
  }

  void _drawMoon(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.8, size.height * 0.13);
    const r = 26.0;

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFFFF3C4).withAlpha(90), const Color(0xFFFFF3C4).withAlpha(0)],
      ).createShader(Rect.fromCircle(center: c, radius: r * 3.2));
    canvas.drawCircle(c, r * 3.2, glow);

    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      Path()..addOval(Rect.fromCircle(center: c + const Offset(11, -6), radius: r * 0.9)),
    );
    canvas.drawPath(moon, Paint()..color = const Color(0xFFFFF3C4));
  }

  @override
  bool shouldRepaint(covariant StarPainter old) =>
      old.density != density || old.showMoon != showMoon;
}
