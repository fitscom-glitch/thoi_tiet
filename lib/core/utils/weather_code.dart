import 'package:flutter/material.dart';

enum WeatherKind { clear, partlyCloudy, cloudy, fog, drizzle, rain, snow, thunder }

/// Ánh xạ mã thời tiết WMO (Open-Meteo) sang loại thời tiết, mô tả, biểu tượng.
class WeatherCode {
  WeatherCode._();

  static WeatherKind kindOf(int code) {
    if (code == 0 || code == 1) return WeatherKind.clear;
    if (code == 2) return WeatherKind.partlyCloudy;
    if (code == 3) return WeatherKind.cloudy;
    if (code == 45 || code == 48) return WeatherKind.fog;
    if (code >= 51 && code <= 57) return WeatherKind.drizzle;
    if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) return WeatherKind.rain;
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) return WeatherKind.snow;
    if (code >= 95) return WeatherKind.thunder;
    return WeatherKind.cloudy;
  }

  static String describe(int code) => switch (code) {
        0 => 'Trời quang',
        1 => 'Ít mây',
        2 => 'Có mây rải rác',
        3 => 'Nhiều mây',
        45 => 'Sương mù',
        48 => 'Sương mù đóng băng',
        51 => 'Mưa phùn nhẹ',
        53 => 'Mưa phùn',
        55 => 'Mưa phùn dày',
        56 || 57 => 'Mưa phùn đóng băng',
        61 => 'Mưa nhẹ',
        63 => 'Mưa vừa',
        65 => 'Mưa to',
        66 || 67 => 'Mưa đóng băng',
        71 => 'Tuyết nhẹ',
        73 => 'Tuyết',
        75 => 'Tuyết dày',
        77 => 'Hạt tuyết',
        80 => 'Mưa rào nhẹ',
        81 => 'Mưa rào',
        82 => 'Mưa rào lớn',
        85 || 86 => 'Mưa tuyết',
        95 => 'Dông',
        96 || 99 => 'Dông kèm mưa đá',
        _ => 'Không xác định',
      };

  static IconData iconFor(WeatherKind kind, bool isDay) => switch (kind) {
        WeatherKind.clear => isDay ? Icons.wb_sunny : Icons.nightlight_round,
        WeatherKind.partlyCloudy => isDay ? Icons.wb_cloudy : Icons.nights_stay,
        WeatherKind.cloudy => Icons.cloud,
        WeatherKind.fog => Icons.foggy,
        WeatherKind.drizzle => Icons.grain,
        WeatherKind.rain => Icons.water_drop,
        WeatherKind.snow => Icons.ac_unit,
        WeatherKind.thunder => Icons.thunderstorm,
      };

  /// Dùng cho widget màn hình chính (TextView hiển thị được emoji).
  static String emojiFor(WeatherKind kind, bool isDay) => switch (kind) {
        WeatherKind.clear => isDay ? '☀️' : '🌙',
        WeatherKind.partlyCloudy => isDay ? '⛅' : '☁️',
        WeatherKind.cloudy => '☁️',
        WeatherKind.fog => '🌫️',
        WeatherKind.drizzle => '🌦️',
        WeatherKind.rain => '🌧️',
        WeatherKind.snow => '❄️',
        WeatherKind.thunder => '⛈️',
      };
}
