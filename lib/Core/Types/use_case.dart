import 'result.dart';

/// Base class for all use cases in the application.
///
/// [T] is the return type, [P] is the parameter type.
///
/// Usage:
/// ```dart
/// class LoginUseCase extends UseCase<LoginModel, LoginParams> {
///   @override
///   Future<Result<LoginModel>> call(LoginParams params) async { ... }
/// }
/// ```
abstract class UseCase<T, P> {
  Future<Result<T>> call(P params);
}

/// Use when a use case requires no parameters.
class NoParams {
  const NoParams();
}
