import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Repositories/i_auth_repository.dart';

/// Registers a new user account.
class SignUpUseCase extends UseCase<LoginModel, SignUpParams> {
  final IAuthRepository _repository;

  SignUpUseCase(this._repository);

  @override
  Future<Result<LoginModel>> call(SignUpParams params) {
    final phoneCountry = _normalizeCountryCode(params.phoneCountry);
    return _repository.signUp(
      name: params.name,
      phoneNumber: params.phoneNumber,
      email: params.email,
      phoneCountry: phoneCountry,
      defaultCountry: params.defaultCountry,
    );
  }

  String _normalizeCountryCode(String code) {
    return code.startsWith('+') ? code : '+$code';
  }
}

class SignUpParams extends Equatable {
  final String name;
  final String phoneNumber;
  final String email;
  final String phoneCountry;
  final String defaultCountry;

  const SignUpParams({
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.phoneCountry,
    required this.defaultCountry,
  });

  @override
  List<Object?> get props =>
      [name, phoneNumber, email, phoneCountry, defaultCountry];
}
