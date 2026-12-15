import '../../../../core/utils/weather_code.dart';
import '../../../locations/domain/entities/place.dart';

class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.tempC,
    required this.feelsLikeC,
    required this.humidity,
    required this.windKmh,
    required this.windDirection,
    required this.pressure,
    required this.precipitation,
    required this.cloudCover,
    required this.code,
    required this.isDay,
  });

  final DateTime time;
  final double tempC;
  final double feelsLikeC;
  final double humidity;
  final double windKmh;
  final double windDirection;
  final double pressure;
  final double precipitation;
  final double cloudCover;
  final int code;
  final bool isDay;

  WeatherKind get kind => WeatherCode.kindOf(code);
}

class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.tempC,
    required this.precipProbability,
    required this.code,
    required this.isDay,
    required this.windKmh,
  });

  final DateTime time;
  final double tempC;
  final double precipProbability;
  final int code;
  final bool isDay;
  final double windKmh;

  WeatherKind get kind => WeatherCode.kindOf(code);
}

class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.code,
    required this.maxC,
    required this.minC,
    required this.sunrise,
    required this.sunset,
    required this.precipProbMax,
    required this.precipSum,
    required this.uvMax,
  });

  final DateTime date;
  final int code;
  final double maxC;
  final double minC;
  final DateTime sunrise;
  final DateTime sunset;
  final double precipProbMax;
  final double precipSum;
  final double uvMax;

  WeatherKind get kind => WeatherCode.kindOf(code);
}

class Weather {
  const Weather({
    required this.place,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
  });

  final Place place;
  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;
  final DateTime fetchedAt;

  DailyForecast get today => daily.first;

  /// 24 giờ tiếp theo, tính từ giờ hiện tại của địa điểm.
  List<HourlyForecast> get nextHours {
    final t = current.time;
    final start = DateTime(t.year, t.month, t.day, t.hour);
    return hourly.where((h) => !h.time.isBefore(start)).take(24).toList();
  }

  List<HourlyForecast> hoursOf(DateTime day) => hourly
      .where((h) => h.time.year == day.year && h.time.month == day.month && h.time.day == day.day)
      .toList();
}
