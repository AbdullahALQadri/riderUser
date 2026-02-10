import 'package:dio/dio.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';

/// Injects authentication headers and common parameters into every request.
///
/// Reads from [SessionManager] instead of global variables.
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final session = sl<SessionManager>();

    // Inject bearer token
    if (session.bearerToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer ${session.bearerToken}';
    }

    // Inject user token for GET requests
    if (options.method == 'GET') {
      options.headers['x-auth-token'] = session.userToken;
    }

    // Inject location via custom headers (avoids leaking in server/proxy logs)
    if (session.latitude.isNotEmpty) {
      options.headers['X-User-Latitude'] = session.latitude;
    }
    if (session.longitude.isNotEmpty) {
      options.headers['X-User-Longitude'] = session.longitude;
    }

    // Inject common parameters
    final commonParams = <String, String>{
      'module_id': '2',
      'user_type': 'user',
      'token': session.userToken,
    };

    if (options.method == 'GET') {
      commonParams['time_zone'] = '';
      options.queryParameters.addAll(commonParams);
    } else {
      // POST — merge into body data
      if (options.data is Map<String, dynamic>) {
        (options.data as Map<String, dynamic>).addAll(commonParams);
      }
    }

    handler.next(options);
  }
}
