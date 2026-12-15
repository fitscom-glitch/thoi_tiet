import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/constants/app_constants.dart';
import 'package:weather_app/features/weather/data/models/weather_model.dart';

void main() {
  test('phân tích JSON Open-Meteo', () {
    final Map<String, dynamic> json = {
      'current': {
        'time': '2026-12-14T10:15',
        'temperature_2m': 24.4,
        'relative_humidity_2m': 70,
        'apparent_temperature': 26.0,
        'is_day': 1,
        'precipitation': 0.0,
        'weather_code': 3,
        'cloud_cover': 90,
        'pressure_msl': 1012.3,
        'wind_speed_10m': 8.5,
        'wind_direction_10m': 90,
      },
      'hourly': {
        'time': ['2026-12-14T09:00', '2026-12-14T10:00', '2026-12-14T11:00'],
        'temperature_2m': [23.0, 24.0, 25.0],
        'precipitation_probability': [10, 20, 30],
        'weather_code': [3, 3, 61],
        'is_day': [1, 1, 1],
        'wind_speed_10m': [7.0, 8.0, 9.0],
      },
      'daily': {
        'time': ['2026-12-14'],
        'weather_code': [61],
        'temperature_2m_max': [28.0],
        'temperature_2m_min': [21.0],
        'sunrise': ['2026-12-14T06:20'],
        'sunset': ['2026-12-14T17:30'],
        'precipitation_probability_max': [60],
        'precipitation_sum': [4.2],
        'uv_index_max': [7.5],
      },
    };

    final w = WeatherModel.fromJson(json, AppConstants.defaultPlace);

    expect(w.current.tempC, 24.4);
    expect(w.current.isDay, isTrue);
    expect(w.nextHours.length, 2); // từ 10:00 trở đi
    expect(w.today.maxC, 28.0);
    expect(w.hoursOf(w.today.date).length, 3);
  });
}
