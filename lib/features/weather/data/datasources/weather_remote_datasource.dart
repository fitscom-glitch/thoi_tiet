import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';

class WeatherRemoteDataSource {
  WeatherRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> fetchForecast(double lat, double lon) async {
    final res = await _dio.get(
      ApiConstants.forecastUrl,
      queryParameters: {
        'latitude': lat,
        'longitude': lon,
        'timezone': 'auto',
        'forecast_days': 7,
        'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,'
            'precipitation,weather_code,cloud_cover,pressure_msl,wind_speed_10m,'
            'wind_direction_10m',
        'hourly': 'temperature_2m,precipitation_probability,weather_code,is_day,wind_speed_10m',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,'
            'precipitation_probability_max,precipitation_sum,uv_index_max',
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }
}
