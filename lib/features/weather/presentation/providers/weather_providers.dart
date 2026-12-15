import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../home_widget/data/widget_updater.dart';
import '../../../locations/presentation/providers/locations_providers.dart';
import '../../data/datasources/weather_remote_datasource.dart';
import '../../data/repositories/weather_repository_impl.dart';
import '../../domain/entities/weather.dart';
import '../../domain/repositories/weather_repository.dart';
import '../../domain/usecases/get_weather.dart';

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => WeatherRepositoryImpl(WeatherRemoteDataSource(ref.watch(dioProvider))),
);

final getWeatherProvider = Provider((ref) => GetWeather(ref.watch(weatherRepositoryProvider)));

final widgetUpdaterProvider = Provider((ref) => WidgetUpdater());

/// Thời tiết của địa điểm đang chọn (hoặc GPS). Tự tải lại khi đổi địa điểm.
final weatherProvider = FutureProvider<Weather>((ref) async {
  final selected = ref.watch(selectedPlaceProvider);
  final place =
      selected ?? await ref.watch(locationServiceProvider).resolveCurrentPlace();

  final weather = await ref.watch(getWeatherProvider)(place);

  await ref.read(placeStoreProvider).writeLastPlace(place);
  try {
    await ref.read(widgetUpdaterProvider).push(weather);
  } catch (_) {
    // Widget chưa được thêm hoặc lỗi cập nhật không được làm hỏng màn hình chính.
  }
  return weather;
});
