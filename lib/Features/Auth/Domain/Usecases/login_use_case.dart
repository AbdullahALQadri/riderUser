import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Repositories/i_auth_repository.dart';

/// Sends an OTP to the given phone number for login.
class LoginUseCase extends UseCase<LoginModel, LoginParams> {
  final IAuthRepository _repository;

  LoginUseCase(this._repository);

  @override
  Future<Result<LoginModel>> call(LoginParams params) {
    final phoneCountry = _normalizeCountryCode(params.phoneCountry);
    return _repository.login(
      phoneNumber: params.phoneNumber,
      phoneCountry: phoneCountry,
    );
  }

  String _normalizeCountryCode(String code) {
    return code.startsWith('+') ? code : '+$code';
  }
}

class LoginParams extends Equatable {
  final String phoneNumber;
  final String phoneCountry;

  const LoginParams({
    required this.phoneNumber,
    required this.phoneCountry,
  });

  @override
  List<Object?> get props => [phoneNumber, phoneCountry];
}
