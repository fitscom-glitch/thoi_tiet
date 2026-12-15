import '../../../locations/domain/entities/place.dart';
import '../entities/weather.dart';

abstract class WeatherRepository {
  Future<Weather> getWeather(Place place);
}
