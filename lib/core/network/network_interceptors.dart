import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import 'network_exception.dart';

/// Logs every outgoing request and incoming response/error at DEBUG level.
class LoggingInterceptor extends Interceptor {
  static final _log = Logger();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _log.d('[API] → ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _log.d('[API] ← ${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log.w('[API] ✗ ${err.requestOptions.uri} — ${err.message}');
    handler.next(err);
  }
}

/// Converts [DioException] into a [DioException] whose [DioException.error]
/// is a strongly-typed [NetworkException].
///
/// The original [DioException.response] is preserved so that downstream
/// retry logic can still inspect status codes.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: NetworkException.fromDioException(err),
      ),
    );
  }
}
