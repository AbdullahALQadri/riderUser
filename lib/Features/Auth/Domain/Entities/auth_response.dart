import 'package:equatable/equatable.dart';

/// Generic API response wrapper for auth endpoints.
///
/// Used by use cases to return typed, status-aware results
/// from the data layer.
class AuthResponse extends Equatable {
  final int status;
  final String? message;
  final String? error;
  final Map<String, dynamic>? rawData;

  const AuthResponse({
    required this.status,
    this.message,
    this.error,
    this.rawData,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      status: (json['status'] as num?)?.toInt() ?? 0,
      message: json['message'] as String?,
      error: json['error'] as String?,
      rawData: json,
    );
  }

  bool get isSuccess => status == 200;

  @override
  List<Object?> get props => [status, message, error];
}
