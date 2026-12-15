import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/utils/weather_code.dart';
import '../../weather/domain/entities/weather.dart';

/// Đẩy dữ liệu sang widget Android dưới dạng một chuỗi JSON.
/// Lưu sẵn cả °C và °F để widget luôn hiện đồng thời.
class WidgetUpdater {
  Future<void> push(Weather w) async {
    await HomeWidget.saveWidgetData<String>('payload', jsonEncode(_payload(w)));
    for (final name in AppConstants.widgetProviders) {
      await HomeWidget.updateWidget(androidName: name);
    }
  }

  /// Hiện trạng thái tạm ("Đang cập nhật…") trên widget mà không đổi số liệu.
  /// Lần [push] kế tiếp sẽ xoá trạng thái này.
  static Future<void> setStatus(String text) async {
    final raw = await HomeWidget.getWidgetData<String>('payload');
    if (raw == null) return;
    final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    map['busy'] = text;
    await HomeWidget.saveWidgetData<String>('payload', jsonEncode(map));
    for (final name in AppConstants.widgetProviders) {
      await HomeWidget.updateWidget(androidName: name);
    }
  }

  Map<String, Object> _payload(Weather w) {
    final c = w.current;
    final today = w.today;

    String deg(double celsius, TemperatureUnit unit) => UnitConverter.short(celsius, unit);
    String range(double min, double max, TemperatureUnit unit) =>
        '${deg(min, unit)} / ${UnitConverter.format(max, unit)}';

    final hours = w.nextHours.take(6).toList();

    return {
      'city': w.place.name,
      'updated': 'Cập nhật ${Fmt.hour(w.fetchedAt)}',
      'theme': _theme(c.kind, c.isDay),
      'icon': _icon(c.kind, c.isDay),
      'temp_c': UnitConverter.celsius(c.tempC),
      'temp_f': UnitConverter.fahrenheit(c.tempC),
      'desc': WeatherCode.describe(c.code),
      'feels': 'Cảm giác ${UnitConverter.celsius(c.feelsLikeC)} · '
          '${UnitConverter.fahrenheit(c.feelsLikeC)}',
      'hilo': '↑${deg(today.maxC, TemperatureUnit.celsius)} '
          '↓${deg(today.minC, TemperatureUnit.celsius)} · '
          '↑${deg(today.maxC, TemperatureUnit.fahrenheit)} '
          '↓${deg(today.minC, TemperatureUnit.fahrenheit)}',
      'hi': '↑ ${UnitConverter.celsius(today.maxC)} · ${UnitConverter.fahrenheit(today.maxC)}',
      'lo': '↓ ${UnitConverter.celsius(today.minC)} · ${UnitConverter.fahrenheit(today.minC)}',
      'details': [
        _item('Độ ẩm', '${c.humidity.round()}%'),
        _item('Gió', '${c.windKmh.round()} km/h ${Fmt.windDirection(c.windDirection)}'),
        _item('Khả năng mưa', '${today.precipProbMax.round()}%'),
        _item('UV cao nhất', '${today.uvMax.round()}'),
        _item('Mặt trời mọc', Fmt.hour(today.sunrise)),
        _item('Mặt trời lặn', Fmt.hour(today.sunset)),
      ],
      'hours': [
        for (var i = 0; i < hours.length; i++)
          {
            'time': i == 0 ? 'Giờ này' : Fmt.hourShort(hours[i].time),
            'icon': _icon(hours[i].kind, hours[i].isDay),
            'c': UnitConverter.celsius(hours[i].tempC),
            'f': UnitConverter.fahrenheit(hours[i].tempC),
          },
      ],
      'days': [
        for (var i = 0; i < w.daily.length && i < 5; i++)
          {
            'day': i == 0 ? 'Nay' : _weekday(w.daily[i].date),
            'icon': _icon(w.daily[i].kind, true),
            'rain': w.daily[i].precipProbMax >= 20 ? '${w.daily[i].precipProbMax.round()}%' : '',
            'c': range(w.daily[i].minC, w.daily[i].maxC, TemperatureUnit.celsius),
            'f': range(w.daily[i].minC, w.daily[i].maxC, TemperatureUnit.fahrenheit),
          },
      ],
    };
  }

  Map<String, String> _item(String label, String value) => {'label': label, 'value': value};

  // Không dùng DateFormat theo locale: isolate chạy nền chưa nạp dữ liệu 'vi'.
  String _weekday(DateTime d) => const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'][d.weekday - 1];

  String _icon(WeatherKind kind, bool isDay) => switch (kind) {
        WeatherKind.clear => isDay ? 'sun' : 'moon',
        WeatherKind.partlyCloudy => isDay ? 'partly_day' : 'partly_night',
        WeatherKind.cloudy => 'cloud',
        WeatherKind.fog => 'fog',
        WeatherKind.drizzle => 'drizzle',
        WeatherKind.rain => 'rain',
        WeatherKind.snow => 'snow',
        WeatherKind.thunder => 'thunder',
      };

  String _theme(WeatherKind kind, bool isDay) => switch (kind) {
        WeatherKind.clear || WeatherKind.partlyCloudy => isDay ? 'day' : 'night',
        WeatherKind.cloudy || WeatherKind.fog => isDay ? 'cloudy' : 'night',
        WeatherKind.drizzle || WeatherKind.rain => 'rain',
        WeatherKind.snow => 'snow',
        WeatherKind.thunder => 'thunder',
      };
}
