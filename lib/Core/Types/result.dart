import 'package:riden_user_app/Core/Error/app_exception.dart';

/// A discriminated union representing either a successful value or a failure.
///
/// Usage:
/// ```dart
/// final result = await repository.login(phone: '123');
/// switch (result) {
///   case Success(:final data):
///     // handle success
///   case Failure(:final exception):
///     // handle error
/// }
/// ```
sealed class Result<T> {
  const Result();

  /// Returns `true` if this is a [Success].
  bool get isSuccess => this is Success<T>;

  /// Returns `true` if this is a [Failure].
  bool get isFailure => this is Failure<T>;

  /// Transforms the success value using [transform], passes failures through.
  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success(:final data) => Success(transform(data)),
      Failure(:final exception) => Failure(exception),
    };
  }

  /// Chains another async operation on success, passes failures through.
  Future<Result<R>> flatMap<R>(Future<Result<R>> Function(T data) transform) {
    return switch (this) {
      Success(:final data) => transform(data),
      Failure(:final exception) => Future.value(Failure(exception)),
    };
  }

  /// Returns the success value or the result of [orElse] on failure.
  T getOrElse(T Function(AppException exception) orElse) {
    return switch (this) {
      Success(:final data) => data,
      Failure(:final exception) => orElse(exception),
    };
  }
}

/// Represents a successful result with [data].
class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);

  @override
  String toString() => 'Success($data)';
}

/// Represents a failed result with an [exception].
class Failure<T> extends Result<T> {
  final AppException exception;
  const Failure(this.exception);

  @override
  String toString() => 'Failure($exception)';
}
