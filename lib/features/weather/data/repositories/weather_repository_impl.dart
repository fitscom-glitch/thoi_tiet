import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../locations/domain/entities/place.dart';
import '../../domain/entities/weather.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_remote_datasource.dart';
import '../models/weather_model.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl(this._remote);

  final WeatherRemoteDataSource _remote;

  @override
  Future<Weather> getWeather(Place place) async {
    try {
      final json = await _remote.fetchForecast(place.latitude, place.longitude);
      return WeatherModel.fromJson(json, place);
    } on DioException catch (e) {
      throw AppException(
        'Không thể tải dữ liệu thời tiết (${e.type.name}). Kiểm tra kết nối mạng.',
      );
    } catch (_) {
      throw const AppException('Dữ liệu thời tiết không hợp lệ.');
    }
  }
}
