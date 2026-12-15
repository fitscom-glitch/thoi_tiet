class ApiConstants {
  ApiConstants._();

  /// Open-Meteo: miễn phí, không cần API key.
  static const forecastUrl = 'https://api.open-meteo.com/v1/forecast';
  static const geocodingUrl = 'https://geocoding-api.open-meteo.com/v1/search';

  /// Dùng để đổi toạ độ GPS thành tên địa điểm.
  static const reverseUrl = 'https://nominatim.openstreetmap.org/reverse';
}
