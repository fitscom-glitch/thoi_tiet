import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/utils/unit_converter.dart';
import 'package:weather_app/core/utils/weather_code.dart';

void main() {
  test('đổi °C sang °F', () {
    expect(UnitConverter.cToF(0), 32);
    expect(UnitConverter.cToF(100), 212);
    expect(UnitConverter.celsius(24.4), '24°C');
    expect(UnitConverter.fahrenheit(24), '75°F');
  });

  test('ánh xạ mã thời tiết WMO', () {
    expect(WeatherCode.kindOf(0), WeatherKind.clear);
    expect(WeatherCode.kindOf(3), WeatherKind.cloudy);
    expect(WeatherCode.kindOf(61), WeatherKind.rain);
    expect(WeatherCode.kindOf(73), WeatherKind.snow);
    expect(WeatherCode.kindOf(95), WeatherKind.thunder);
  });
}
