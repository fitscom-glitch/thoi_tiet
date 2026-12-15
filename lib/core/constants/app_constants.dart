import '../../features/locations/domain/entities/place.dart';

class AppConstants {
  AppConstants._();

  /// Tên class AppWidgetProvider (Kotlin) trong android/.
  static const widgetProviders = [
    'WeatherWidgetSmall',
    'WeatherWidgetProvider',
    'WeatherWidgetLarge',
  ];
  static const bgTaskName = 'weather_widget_refresh';

  static const defaultPlace = Place(
    name: 'Hà Nội',
    subtitle: 'Việt Nam',
    latitude: 21.0285,
    longitude: 105.8542,
  );
}
