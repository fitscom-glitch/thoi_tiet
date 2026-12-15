import 'package:home_widget/home_widget.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/utils/weather_code.dart';
import '../../weather/domain/entities/weather.dart';

/// Đẩy dữ liệu sang widget Android. Lưu sẵn cả °C và °F để widget luôn hiện đồng thời.
class WidgetUpdater {
  Future<void> push(Weather w) async {
    final c = w.current;
    final today = w.daily.first;

    final data = <String, String>{
      'city': w.place.name,
      'emoji': WeatherCode.emojiFor(c.kind, c.isDay),
      'temp_c': UnitConverter.celsius(c.tempC),
      'temp_f': UnitConverter.fahrenheit(c.tempC),
      'desc': '${WeatherCode.describe(c.code)} · ${Fmt.hour(w.fetchedAt)}',
      'hilo': '↑ ${UnitConverter.celsius(today.maxC)} · ${UnitConverter.fahrenheit(today.maxC)}'
          '   ↓ ${UnitConverter.celsius(today.minC)} · ${UnitConverter.fahrenheit(today.minC)}',
    };

    for (final e in data.entries) {
      await HomeWidget.saveWidgetData<String>(e.key, e.value);
    }
    await HomeWidget.updateWidget(androidName: AppConstants.widgetProvider);
  }
}
