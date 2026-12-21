import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import '../core/error/failure.dart';


final dioProvider = Provider<Dio>((ref) => AppConfig.createDio());

final dioServiceProvider = Provider<DioService>(
  (ref) => DioService(ref.watch(dioProvider)),
);

/// Thin wrapper over Dio: returns the response body and converts every
/// [DioException] into a [Failure], so upper layers never see Dio types.
class DioService {
  DioService(this._dio);

  final Dio _dio;

  Future<T> get<T>(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final res = await _dio.get<T>(path, queryParameters: queryParameters);
      final data = res.data;
      if (data == null) {
        throw const Failure(FailureType.unknown, 'Empty response');
      }
      return data;
    } on DioException catch (e) {
      throw Failure.fromDio(e);
    }
  }
}
