import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Chớp sáng toàn màn hình theo chu kỳ 8 giây (hai lần nháy).
class LightningPainter extends CustomPainter {
  LightningPainter({required this.time}) : super(repaint: time);

  final ValueListenable<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final p = time.value % 8.0;
    double a = 0;
    if (p < 0.12) {
      a = 1 - p / 0.12;
    } else if (p > 0.25 && p < 0.35) {
      a = 0.6 * (1 - (p - 0.25) / 0.1);
    }
    if (a <= 0) return;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white.withAlpha((a * 110).round()),
    );
  }

  @override
  bool shouldRepaint(covariant LightningPainter old) => false;
}
