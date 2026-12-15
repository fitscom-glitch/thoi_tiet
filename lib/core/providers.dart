import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'network/dio_client.dart';

/// Được override trong main() sau khi khởi tạo SharedPreferences.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider chưa được override'),
);

final dioProvider = Provider<Dio>((ref) => createDio());
