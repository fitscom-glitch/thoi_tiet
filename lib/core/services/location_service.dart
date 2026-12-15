import 'package:geolocator/geolocator.dart';

import '../../features/locations/data/geocoding_remote_datasource.dart';
import '../../features/locations/data/place_local_datasource.dart';
import '../../features/locations/domain/entities/place.dart';
import '../constants/app_constants.dart';

/// Lấy vị trí GPS hiện tại. Nếu bị từ chối quyền hoặc lỗi,
/// dùng vị trí gần nhất đã lưu (hoặc Hà Nội).
class LocationService {
  LocationService(this._geocoding, this._store);

  final GeocodingRemoteDataSource _geocoding;
  final PlaceLocalDataSource _store;

  Place get _fallback => _store.readLastPlace() ?? AppConstants.defaultPlace;

  /// Dùng trong isolate nền (widget). Ở đây không thể xin quyền, nên chỉ lấy GPS
  /// khi người dùng đã cấp "Luôn cho phép"; nếu không thì dùng địa điểm đã lưu.
  Future<Place> resolveInBackground() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return _fallback;
      if (await Geolocator.checkPermission() != LocationPermission.always) {
        return _fallback;
      }

      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 15),
          ),
        );
      } catch (_) {
        pos = await Geolocator.getLastKnownPosition();
      }
      if (pos == null) return _fallback;

      final place = await _geocoding.reverse(pos.latitude, pos.longitude) ??
          Place(
            name: 'Vị trí hiện tại',
            latitude: pos.latitude,
            longitude: pos.longitude,
          );
      await _store.writeLastPlace(place);
      return place;
    } catch (_) {
      return _fallback;
    }
  }

  Future<Place> resolveCurrentPlace() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return _fallback;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return _fallback;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
      final named = await _geocoding.reverse(pos.latitude, pos.longitude);
      return named ??
          Place(
            name: 'Vị trí hiện tại',
            latitude: pos.latitude,
            longitude: pos.longitude,
          );
    } catch (_) {
      return _fallback;
    }
  }
}
