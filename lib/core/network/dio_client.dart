import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import 'network_interceptors.dart';

/// Provides a pre-configured [Dio] instance shared across all remote
/// data-sources.
///
/// Interceptors applied (in order):
///   1. [LoggingInterceptor] — logs every request / response / error.
///   2. [ErrorInterceptor]   — converts [DioException] errors into typed
///                             [NetworkException] values while preserving the
///                             original response for retry-logic inspection.
class DioClient {
  late final Dio dio;

  DioClient() {
    dio =
        Dio(
            BaseOptions(
              baseUrl: AppConstants.binanceRestBaseUrl,
              connectTimeout: AppConstants.apiTimeout,
              receiveTimeout: AppConstants.apiTimeout,
              headers: const {'Accept': 'application/json'},
            ),
          )
          ..interceptors.add(LoggingInterceptor())
          ..interceptors.add(ErrorInterceptor());
  }
}
