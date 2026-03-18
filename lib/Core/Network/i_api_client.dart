import 'package:riden_user_app/Core/Types/result.dart';

/// Abstract interface for API clients.
///
/// Both [ApiClient] and [MockApiClient] implement this interface,
/// allowing data sources to be agnostic about mocking.
abstract class IApiClient {
  /// POST [path] with [data] body. Returns typed [Result].
  Future<Result<Map<String, dynamic>>> post(
    String path,
    Map<String, dynamic> data,
  );

  /// GET [path] with [queryParams]. Returns typed [Result].
  Future<Result<Map<String, dynamic>>> get(
    String path,
    Map<String, dynamic> queryParams,
  );
}
