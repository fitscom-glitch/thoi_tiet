import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../core/utils/weather_code.dart';
import 'painters/cloud_painter.dart';
import 'painters/lightning_painter.dart';
import 'painters/rain_painter.dart';
import 'painters/snow_painter.dart';
import 'painters/star_painter.dart';
import 'painters/sun_painter.dart';

/// Nền động: gradient đổi mượt theo thời tiết + các lớp hoạt ảnh (mưa, tuyết,
/// mây, sao, nắng, sấm chớp) chạy bằng một Ticker duy nhất.
class WeatherBackground extends StatefulWidget {
  const WeatherBackground({super.key, required this.kind, required this.isDay});

  final WeatherKind kind;
  final bool isDay;

  @override
  State<WeatherBackground> createState() => _WeatherBackgroundState();
}

class _WeatherBackgroundState extends State<WeatherBackground>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<double> _time = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) => _time.value = elapsed.inMicroseconds / 1e6)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  Widget _layer(CustomPainter painter) =>
      Positioned.fill(child: CustomPaint(painter: painter));

  List<Widget> _layers() {
    final t = _time;
    final day = widget.isDay;
    switch (widget.kind) {
      case WeatherKind.clear:
        return day
            ? [_layer(SunPainter(time: t))]
            : [_layer(StarPainter(time: t))];
      case WeatherKind.partlyCloudy:
        return [
          if (day) _layer(SunPainter(time: t, strength: 0.7)) else _layer(StarPainter(time: t, density: 0.6)),
          _layer(CloudPainter(time: t, count: 3)),
        ];
      case WeatherKind.cloudy:
        return [_layer(CloudPainter(time: t, count: 7, darkness: 0.35))];
      case WeatherKind.fog:
        return [_layer(CloudPainter(time: t, count: 6, darkness: 0.1, fog: true))];
      case WeatherKind.drizzle:
        return [
          _layer(CloudPainter(time: t, count: 5, darkness: 0.45)),
          _layer(RainPainter(time: t, intensity: 0.35)),
        ];
      case WeatherKind.rain:
        return [
          _layer(CloudPainter(time: t, count: 7, darkness: 0.6)),
          _layer(RainPainter(time: t)),
        ];
      case WeatherKind.snow:
        return [
          _layer(CloudPainter(time: t, count: 5, darkness: 0.3)),
          _layer(SnowPainter(time: t)),
        ];
      case WeatherKind.thunder:
        return [
          _layer(CloudPainter(time: t, count: 8, darkness: 0.8)),
          _layer(RainPainter(time: t)),
          _layer(LightningPainter(time: t)),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 1200),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _gradient(widget.kind, widget.isDay),
        ),
      ),
      child: RepaintBoundary(
        child: Stack(fit: StackFit.expand, children: _layers()),
      ),
    );
  }
}

/// Luôn trả về đúng 3 màu để AnimatedContainer nội suy mượt giữa các trạng thái.
List<Color> _gradient(WeatherKind kind, bool day) {
  Color c(int v) => Color(v);
  return switch (kind) {
    WeatherKind.clear => day
        ? [c(0xFF2E86DE), c(0xFF54A0FF), c(0xFF8FD3FE)]
        : [c(0xFF0B1026), c(0xFF1B2A5C), c(0xFF2C3E7A)],
    WeatherKind.partlyCloudy => day
        ? [c(0xFF3A7BD5), c(0xFF6FA8DC), c(0xFFA8C8E8)]
        : [c(0xFF0F172A), c(0xFF22305A), c(0xFF384A7A)],
    WeatherKind.cloudy => day
        ? [c(0xFF5D6D7E), c(0xFF8395A7), c(0xFFAAB7C4)]
        : [c(0xFF1C232E), c(0xFF2C3645), c(0xFF3E4A5C)],
    WeatherKind.fog => day
        ? [c(0xFF7F8C8D), c(0xFFA4B0B5), c(0xFFC5CDD0)]
        : [c(0xFF2A3036), c(0xFF3B444B), c(0xFF4F5A62)],
    WeatherKind.drizzle || WeatherKind.rain => day
        ? [c(0xFF3B4A5A), c(0xFF5B6E82), c(0xFF7C90A5)]
        : [c(0xFF10151C), c(0xFF1E2833), c(0xFF2C3A48)],
    WeatherKind.snow => day
        ? [c(0xFF7A8FA6), c(0xFFA9BAC9), c(0xFFD6E0E8)]
        : [c(0xFF1A2230), c(0xFF2E3B4E), c(0xFF47566B)],
    WeatherKind.thunder => day
        ? [c(0xFF2B2F3A), c(0xFF424A5A), c(0xFF5C6678)]
        : [c(0xFF0A0C12), c(0xFF181C26), c(0xFF262C3A)],
  };
}
