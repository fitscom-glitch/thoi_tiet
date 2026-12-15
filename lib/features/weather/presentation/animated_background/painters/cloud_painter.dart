import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Mây trôi (hoặc sương mù khi [fog] = true). Mỗi đám mây là cụm hình tròn
/// với gradient xuyên tâm nên rìa mềm mà không cần blur tốn tài nguyên.
class CloudPainter extends CustomPainter {
  CloudPainter({
    required this.time,
    this.count = 5,
    this.darkness = 0,
    this.fog = false,
  }) : super(repaint: time);

  final ValueListenable<double> time;
  final int count;
  final double darkness; // 0 = trắng, 1 = xám đậm
  final bool fog;

  // (dx, dy, bán kính) của từng "cụm" tạo thành một đám mây.
  static const _puffs = [
    (0.0, 0.0, 38.0),
    (45.0, -14.0, 48.0),
    (95.0, 0.0, 42.0),
    (140.0, 8.0, 32.0),
    (60.0, 12.0, 40.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final base = Color.lerp(Colors.white, const Color(0xFF3B4656), darkness)!;

    for (var i = 0; i < count; i++) {
      final r = Random(i * 31 + 7);
      final scale = fog ? 2.2 + r.nextDouble() * 1.3 : 0.9 + r.nextDouble() * 0.9;
      final yFrac = fog ? 0.35 + r.nextDouble() * 0.55 : 0.04 + r.nextDouble() * 0.38;
      final speed = 0.006 + r.nextDouble() * 0.012;
      final alpha = fog ? 70 : 120 + r.nextInt(90);
      final startX = r.nextDouble();

      final cloudW = 220.0 * scale;
      final travel = size.width + cloudW * 2;
      final x = ((startX + t * speed) % 1.0) * travel - cloudW;
      final y = yFrac * size.height;

      _drawCloud(canvas, Offset(x, y), scale, base.withAlpha(alpha));
    }
  }

  void _drawCloud(Canvas canvas, Offset origin, double scale, Color color) {
    for (final (dx, dy, radius) in _puffs) {
      final center = origin + Offset(dx * scale, dy * scale);
      final rad = radius * scale * 1.3;
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withAlpha(0)],
          stops: const [0.45, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: rad));
      canvas.drawCircle(center, rad, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CloudPainter old) =>
      old.count != count || old.darkness != darkness || old.fog != fog;
}
