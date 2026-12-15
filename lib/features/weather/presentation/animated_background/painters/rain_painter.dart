import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class _Drop {
  const _Drop(this.x, this.phase, this.speed, this.length);
  final double x;
  final double phase;
  final double speed;
  final double length;
}

class RainPainter extends CustomPainter {
  RainPainter({required this.time, this.intensity = 1.0}) : super(repaint: time);

  final ValueListenable<double> time;
  final double intensity;

  static final List<_Drop> _drops = List.generate(220, (i) {
    final r = Random(i * 7 + 3);
    return _Drop(r.nextDouble(), r.nextDouble(), 0.7 + r.nextDouble() * 0.9, 12 + r.nextDouble() * 18);
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final count = (_drops.length * intensity).round().clamp(0, _drops.length);
    final slant = size.height * 0.12;
    final paint = Paint()
      ..color = Colors.white.withAlpha(95)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < count; i++) {
      final d = _drops[i];
      final progress = (d.phase + t * d.speed) % 1.0;
      final y = progress * (size.height + d.length) - d.length;
      final x = d.x * (size.width + slant) - slant + progress * slant;
      canvas.drawLine(Offset(x, y), Offset(x + d.length * 0.15, y + d.length), paint);
    }
  }

  @override
  bool shouldRepaint(covariant RainPainter old) => old.intensity != intensity;
}
