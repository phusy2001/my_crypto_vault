import 'package:dio/dio.dart';

/// Typed exception produced by [ErrorInterceptor] for every failed request.
///
/// Repositories should catch this and map it to [NetworkFailure].
class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  const NetworkException(this.message, {this.statusCode});

  factory NetworkException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException('Connection timed out');

      case DioExceptionType.connectionError:
        return const NetworkException('No internet connection');

      case DioExceptionType.cancel:
        return const NetworkException('Request cancelled');

      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        if (status == 429 || status == 418) {
          return NetworkException('Rate limit exceeded', statusCode: status);
        }
        if (status != null && status >= 500) {
          return NetworkException('Server error ($status)', statusCode: status);
        }
        return NetworkException(
          e.response?.statusMessage ?? 'Unexpected response',
          statusCode: status,
        );

      default:
        return NetworkException(e.message ?? 'Network error');
    }
  }

  bool get isRateLimit => statusCode == 429 || statusCode == 418;
  bool get isServerError => statusCode != null && statusCode! >= 500;

  @override
  String toString() => 'NetworkException($statusCode): $message';
}
