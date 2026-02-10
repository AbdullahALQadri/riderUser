import 'package:dio/dio.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Network/session_expiry_handler.dart';

/// Intercepts 419 session-expired responses and delegates handling
/// to [SessionExpiryHandler], which is implemented in the UI layer.
///
/// This keeps the network layer decoupled from Flutter widgets and navigation.
class SessionExpiryInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _checkSessionExpiry(response.statusCode);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _checkSessionExpiry(err.response?.statusCode);
    handler.next(err);
  }

  void _checkSessionExpiry(int? statusCode) {
    if (statusCode == 419) {
      if (sl.isRegistered<SessionExpiryHandler>()) {
        sl<SessionExpiryHandler>().onSessionExpired();
      }
    }
  }
}
