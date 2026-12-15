import '../../../locations/domain/entities/place.dart';
import '../../domain/entities/weather.dart';

double _n(dynamic v) => (v as num?)?.toDouble() ?? 0;
List _list(Map m, String key) => (m[key] as List?) ?? const [];

class WeatherModel extends Weather {
  const WeatherModel({
    required super.place,
    required super.current,
    required super.hourly,
    required super.daily,
    required super.fetchedAt,
  });

  /// Phân tích JSON của Open-Meteo. Thời gian là giờ địa phương của địa điểm.
  factory WeatherModel.fromJson(Map<String, dynamic> json, Place place) {
    final cur = json['current'] as Map;
    final h = json['hourly'] as Map;
    final d = json['daily'] as Map;

    final current = CurrentWeather(
      time: DateTime.parse(cur['time'] as String),
      tempC: _n(cur['temperature_2m']),
      feelsLikeC: _n(cur['apparent_temperature']),
      humidity: _n(cur['relative_humidity_2m']),
      windKmh: _n(cur['wind_speed_10m']),
      windDirection: _n(cur['wind_direction_10m']),
      pressure: _n(cur['pressure_msl']),
      precipitation: _n(cur['precipitation']),
      cloudCover: _n(cur['cloud_cover']),
      code: _n(cur['weather_code']).toInt(),
      isDay: _n(cur['is_day']) == 1,
    );

    final hTimes = _list(h, 'time');
    final hourly = [
      for (var i = 0; i < hTimes.length; i++)
        HourlyForecast(
          time: DateTime.parse(hTimes[i] as String),
          tempC: _n(_list(h, 'temperature_2m')[i]),
          precipProbability: _n(_list(h, 'precipitation_probability')[i]),
          code: _n(_list(h, 'weather_code')[i]).toInt(),
          isDay: _n(_list(h, 'is_day')[i]) == 1,
          windKmh: _n(_list(h, 'wind_speed_10m')[i]),
        ),
    ];

    final dTimes = _list(d, 'time');
    final daily = [
      for (var i = 0; i < dTimes.length; i++)
        DailyForecast(
          date: DateTime.parse(dTimes[i] as String),
          code: _n(_list(d, 'weather_code')[i]).toInt(),
          maxC: _n(_list(d, 'temperature_2m_max')[i]),
          minC: _n(_list(d, 'temperature_2m_min')[i]),
          sunrise: DateTime.parse(_list(d, 'sunrise')[i] as String),
          sunset: DateTime.parse(_list(d, 'sunset')[i] as String),
          precipProbMax: _n(_list(d, 'precipitation_probability_max')[i]),
          precipSum: _n(_list(d, 'precipitation_sum')[i]),
          uvMax: _n(_list(d, 'uv_index_max')[i]),
        ),
    ];

    return WeatherModel(
      place: place,
      current: current,
      hourly: hourly,
      daily: daily,
      fetchedAt: DateTime.now(),
    );
  }
}
