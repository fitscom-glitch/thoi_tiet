import 'package:dio/dio.dart';

Dio createDio() => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'User-Agent': 'FlutterWeatherApp/1.0'},
      ),
    );
