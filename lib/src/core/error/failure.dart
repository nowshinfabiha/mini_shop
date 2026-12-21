import 'dart:io';

import 'package:dio/dio.dart';

enum FailureType { noInternet, timeout, server, unknown }

class Failure implements Exception {
  const Failure(this.type, this.message);

  final FailureType type;
  final String message;

  factory Failure.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
        return const Failure(FailureType.noInternet, 'No internet connection');
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const Failure(FailureType.timeout, 'The request timed out');
      case DioExceptionType.badResponse:
        return Failure(
            FailureType.server, 'Server error (${e.response?.statusCode})');
            case DioExceptionType.unknown:
        if (e.error is SocketException) {
          return const Failure(FailureType.noInternet, 'No internet connection');
        }
        return const Failure(FailureType.unknown, 'Something went wrong');
      default:
        return const Failure(FailureType.unknown, 'Something went wrong');
    }
  }

  @override
  String toString() => message;
}