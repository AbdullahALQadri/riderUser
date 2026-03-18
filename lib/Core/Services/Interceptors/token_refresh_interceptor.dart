import 'package:dio/dio.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Network/token_service.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';

/// Handles 498 status codes by regenerating the bearer token and retrying.
/// Uses [QueuedInterceptorsWrapper] to prevent concurrent refresh attempts.
///
/// Delegates token generation to [TokenService] (single source of truth).
class TokenRefreshInterceptor extends QueuedInterceptorsWrapper {
  final Dio _dio;

  TokenRefreshInterceptor(this._dio);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 498) {
      try {
        final tokenService = sl<TokenService>();
        final session = sl<SessionManager>();

        final newToken = await tokenService.generateBearerToken();
        if (newToken != null) {
          session.setBearerToken(newToken);

          // Retry the original request with the new token
          final options = err.requestOptions;
          options.headers['Authorization'] = 'Bearer $newToken';

          final response = await _dio.fetch(options);
          return handler.resolve(response);
        }
      } catch (_) {
        // Fall through to reject
      }
    }

    handler.next(err);
  }
}
