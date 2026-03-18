import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Logs HTTP requests and responses in debug mode only.
/// Masks sensitive headers (Authorization, x-auth-token) to avoid
/// leaking credentials in debug output.
class LoggingInterceptor extends Interceptor {
  static const _sensitiveHeaders = {'authorization', 'x-auth-token'};

  Map<String, dynamic> _maskHeaders(Map<String, dynamic> headers) {
    return headers.map((key, value) {
      if (_sensitiveHeaders.contains(key.toLowerCase()) &&
          value is String &&
          value.length > 8) {
        return MapEntry(key, '${value.substring(0, 8)}***');
      }
      return MapEntry(key, value);
    });
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('┌── DIO REQUEST ──────────────────────────');
      debugPrint('│ ${options.method} ${options.uri}');
      debugPrint('│ Headers: ${_maskHeaders(options.headers)}');
      if (options.data != null) {
        debugPrint('│ Body: ${options.data}');
      }
      debugPrint('└─────────────────────────────────────────');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('┌── DIO RESPONSE ─────────────────────────');
      debugPrint('│ ${response.statusCode} ${response.requestOptions.uri}');
      debugPrint('│ Data: ${response.data}');
      debugPrint('└─────────────────────────────────────────');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('┌── DIO ERROR ────────────────────────────');
      debugPrint('│ ${err.type}: ${err.message}');
      debugPrint('│ ${err.requestOptions.method} ${err.requestOptions.uri}');
      if (err.response != null) {
        debugPrint('│ Status: ${err.response?.statusCode}');
        debugPrint('│ Data: ${err.response?.data}');
      }
      debugPrint('└─────────────────────────────────────────');
    }
    handler.next(err);
  }
}
