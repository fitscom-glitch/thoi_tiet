import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../domain/entities/place.dart';

class GeocodingRemoteDataSource {
  GeocodingRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Place>> search(String query) async {
    final res = await _dio.get(
      ApiConstants.geocodingUrl,
      queryParameters: {'name': query, 'count': 8, 'language': 'vi', 'format': 'json'},
    );
    final results = (res.data['results'] as List?) ?? const [];
    return results.map((e) {
      final m = e as Map<String, dynamic>;
      final subtitle = [m['admin1'], m['country']]
          .whereType<String>()
          .where((s) => s.isNotEmpty)
          .join(', ');
      return Place(
        name: m['name'] as String,
        subtitle: subtitle,
        latitude: (m['latitude'] as num).toDouble(),
        longitude: (m['longitude'] as num).toDouble(),
      );
    }).toList();
  }

  /// Đổi toạ độ thành tên địa điểm. Trả về null nếu thất bại.
  Future<Place?> reverse(double lat, double lon) async {
    try {
      final res = await _dio.get(
        ApiConstants.reverseUrl,
        queryParameters: {
          'format': 'jsonv2',
          'lat': lat,
          'lon': lon,
          'zoom': 10,
          'accept-language': 'vi',
        },
      );
      final addr = (res.data['address'] as Map?)?.cast<String, dynamic>() ?? {};
      final name = (addr['city'] ??
          addr['town'] ??
          addr['village'] ??
          addr['suburb'] ??
          addr['county'] ??
          addr['state']) as String?;
      if (name == null) return null;
      final subtitle = [addr['state'], addr['country']]
          .whereType<String>()
          .where((s) => s != name)
          .join(', ');
      return Place(name: name, subtitle: subtitle, latitude: lat, longitude: lon);
    } catch (_) {
      return null;
    }
  }
}
