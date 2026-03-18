import 'package:riden_user_app/Core/Error/app_exception.dart';
import 'package:riden_user_app/Core/Types/result.dart';

/// Shared helpers for parsing API responses in repository implementations.
///
/// All REST API repositories return `{status: 200, data: ...}` on success.
/// This mixin centralises the success check and failure-mapping logic,
/// eliminating the identical `_isSuccess` boilerplate from every repository.
mixin ApiResponseMixin {
  /// Returns `true` when the API response indicates success (status == 200).
  bool isApiSuccess(Map<String, dynamic> data) {
    final status = data['status'];
    if (status is num) return status.toInt() == 200;
    if (status is String) return status == '200';
    return false;
  }

  /// Extracts a typed failure [Result] from a non-200 API response.
  Failure<T> apiFailure<T>(
    Map<String, dynamic> data, {
    String fallbackMessage = 'Request failed',
  }) {
    return Failure(ServerException(
      data['error']?.toString() ?? fallbackMessage,
      statusCode: (data['status'] as num?)?.toInt(),
    ));
  }
}
