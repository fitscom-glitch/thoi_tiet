import '../../../locations/domain/entities/place.dart';
import '../entities/weather.dart';
import '../repositories/weather_repository.dart';

class GetWeather {
  const GetWeather(this._repository);

  final WeatherRepository _repository;

  Future<Weather> call(Place place) => _repository.getWeather(place);
}
