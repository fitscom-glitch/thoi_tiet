import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class _Flake {
  const _Flake(this.x, this.phase, this.speed, this.radius, this.sway, this.swayFreq);
  final double x;
  final double phase;
  final double speed;
  final double radius;
  final double sway;
  final double swayFreq;
}

class SnowPainter extends CustomPainter {
  SnowPainter({required this.time}) : super(repaint: time);

  final ValueListenable<double> time;

  static final List<_Flake> _flakes = List.generate(130, (i) {
    final r = Random(i * 13 + 5);
    return _Flake(
      r.nextDouble(),
      r.nextDouble(),
      0.04 + r.nextDouble() * 0.07,
      1.5 + r.nextDouble() * 3.0,
      8 + r.nextDouble() * 24,
      0.6 + r.nextDouble() * 1.2,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final paint = Paint()..color = Colors.white.withAlpha(215);
    for (final f in _flakes) {
      final progress = (f.phase + t * f.speed) % 1.0;
      final y = progress * (size.height + 20) - 10;
      final x = f.x * size.width + sin(t * f.swayFreq + f.phase * 6.28) * f.sway;
      canvas.drawCircle(Offset(x, y), f.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SnowPainter old) => false;
}
