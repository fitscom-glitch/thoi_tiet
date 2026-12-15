import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../features/home_widget/data/widget_updater.dart';
import '../../features/locations/data/geocoding_remote_datasource.dart';
import '../../features/locations/data/place_local_datasource.dart';
import '../../features/weather/data/datasources/weather_remote_datasource.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../constants/app_constants.dart';
import '../network/dio_client.dart';
import 'location_service.dart';

/// Lấy thời tiết mới (địa điểm chọn tay, GPS nền hoặc địa điểm đã lưu) và đẩy sang widget.
/// [showStatus] = true khi người dùng bấm nút cập nhật: hiện "Đang cập nhật…".
Future<bool> refreshWidget({bool showStatus = false}) async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (showStatus) await WidgetUpdater.setStatus('Đang cập nhật…');
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final store = PlaceLocalDataSource(prefs);
    // Thành phố chọn tay thì giữ nguyên; chế độ GPS thì lấy vị trí mới
    // (cần quyền "Luôn cho phép", nếu không dùng địa điểm đã lưu).
    final place = store.readSelected() ??
        await LocationService(GeocodingRemoteDataSource(createDio()), store)
            .resolveInBackground();

    final repo = WeatherRepositoryImpl(WeatherRemoteDataSource(createDio()));
    final weather = await repo.getWeather(place);
    await WidgetUpdater().push(weather);
    return true;
  } catch (_) {
    if (showStatus) {
      try {
        await WidgetUpdater.setStatus('Cập nhật lỗi, thử lại');
      } catch (_) {}
    }
    return false;
  }
}

/// Chạy trong isolate nền (WorkManager, mỗi ~30 phút).
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) => refreshWidget());
}

/// Chạy khi bấm nút cập nhật trên widget (home_widget gọi vào isolate nền).
@pragma('vm:entry-point')
Future<void> widgetInteractivityCallback(Uri? uri) async {
  if (uri?.host == 'refresh') await refreshWidget(showStatus: true);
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
