import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../features/home_widget/data/widget_updater.dart';
import '../../features/locations/data/place_local_datasource.dart';
import '../../features/weather/data/datasources/weather_remote_datasource.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../constants/app_constants.dart';
import '../network/dio_client.dart';

/// Chạy trong isolate nền: lấy thời tiết mới và cập nhật widget.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final prefs = await SharedPreferences.getInstance();
      final store = PlaceLocalDataSource(prefs);
      final place =
          store.readSelected() ?? store.readLastPlace() ?? AppConstants.defaultPlace;

      final repo = WeatherRepositoryImpl(WeatherRemoteDataSource(createDio()));
      final weather = await repo.getWeather(place);
      await WidgetUpdater().push(weather);
      return true;
    } catch (_) {
      return false;
    }
  });
}

class BackgroundService {
  BackgroundService._();

  static Future<void> init() async {
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().registerPeriodicTask(
      AppConstants.bgTaskName,
      AppConstants.bgTaskName,
      frequency: const Duration(minutes: 30),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }
}
