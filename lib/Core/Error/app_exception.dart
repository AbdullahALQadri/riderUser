/// Base exception class for all application errors.
/// Used with [Result] to provide typed error handling throughout the app.
sealed class AppException {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => '$runtimeType($message, statusCode: $statusCode)';
}

/// Error returned by the server (non-2xx response with a body).
class ServerException extends AppException {
  final Map<String, dynamic>? data;

  const ServerException(super.message, {super.statusCode, this.data});
}

/// Network-level failure (no internet, DNS failure, timeout, etc.).
class NetworkException extends AppException {
  const NetworkException(super.message, {super.statusCode});
}

/// HTTP 419 — session expired, user must re-authenticate.
class SessionExpiredException extends AppException {
  const SessionExpiredException([
    super.message = 'Session expired. Please log in again.',
  ]) : super(statusCode: 419);
}

/// HTTP 498 — bearer token expired, should be refreshed automatically.
class TokenExpiredException extends AppException {
  const TokenExpiredException([
    super.message = 'Token expired.',
  ]) : super(statusCode: 498);
}

/// Catch-all for unexpected failures.
class UnknownException extends AppException {
  final Object? originalError;

  const UnknownException([
    super.message = 'Something went wrong. Please try again.',
    this.originalError,
  ]);
}
