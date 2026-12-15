enum TemperatureUnit {
  celsius,
  fahrenheit;

  TemperatureUnit get other =>
      this == TemperatureUnit.celsius ? TemperatureUnit.fahrenheit : TemperatureUnit.celsius;
}

class UnitConverter {
  UnitConverter._();

  static double cToF(double c) => c * 9 / 5 + 32;

  static double value(double c, TemperatureUnit unit) =>
      unit == TemperatureUnit.celsius ? c : cToF(c);

  /// Ví dụ: 24°C hoặc 75°F
  static String format(double c, TemperatureUnit unit) =>
      '${value(c, unit).round()}°${unit == TemperatureUnit.celsius ? 'C' : 'F'}';

  /// Ví dụ: 24°
  static String short(double c, TemperatureUnit unit) => '${value(c, unit).round()}°';

  static String celsius(double c) => format(c, TemperatureUnit.celsius);
  static String fahrenheit(double c) => format(c, TemperatureUnit.fahrenheit);
}
