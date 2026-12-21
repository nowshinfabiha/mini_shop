import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// App-wide constants and the Dio factory.
class AppConfig {
  AppConfig._();

  static const appName = 'Mini Shop';
  static const baseUrl = 'https://dummyjson.com';
  static const seedColorHex = '#6750A4';

  static const pageSize = 10;
  static const deliveryCharge = 5.0; // fixed, in USD
  static const searchDebounce = Duration(milliseconds: 400);
  static const loadMoreThreshold = 300.0; // px from bottom that triggers paging

  static Dio createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: const {'Accept': 'application/json'},
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(requestBody: false, responseBody: false));
    }
    return dio;
  }
}