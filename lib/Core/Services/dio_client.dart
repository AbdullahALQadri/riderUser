import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:riden_user_app/Core/Security/pinned_certificates.dart';

import 'package:riden_user_app/Config/Constants/app_config.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/token_refresh_interceptor.dart';
import 'interceptors/session_expiry_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

/// Centralized Dio HTTP client with interceptors for auth, token refresh,
/// session management, and debug logging.
///
/// Enforces HTTPS-only connections and certificate pinning in release builds.
class DioClient {
  late final Dio dio;

  DioClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: Config.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // HTTPS enforcement: reject any non-HTTPS request.
    dio.interceptors.add(_HttpsEnforcementInterceptor());

    dio.interceptors.addAll([
      AuthInterceptor(),
      TokenRefreshInterceptor(dio),
      SessionExpiryInterceptor(),
      LoggingInterceptor(),
    ]);

    // Certificate pinning (release builds only).
    if (!kDebugMode && PinnedCertificates.sha1Fingerprints.isNotEmpty) {
      _enableCertificatePinning();
    }
  }

  void _enableCertificatePinning() {
    (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) {
        if (host != PinnedCertificates.expectedHost) return false;

        final fingerprint = cert.sha1
            .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
            .join(':');
        return PinnedCertificates.sha1Fingerprints.contains(fingerprint);
      };
      return client;
    };
  }
}

/// Rejects requests that do not use HTTPS.
class _HttpsEnforcementInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final uri = options.uri;
    if (uri.scheme != 'https') {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          message: 'Only HTTPS connections are allowed. '
              'Attempted: ${uri.scheme}://${uri.host}',
        ),
      );
      return;
    }
    handler.next(options);
  }
}
