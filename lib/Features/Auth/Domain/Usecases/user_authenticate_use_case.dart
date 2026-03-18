import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Repositories/i_auth_repository.dart';

/// Authenticates a user via phone number + OTP (mobile login).
class UserAuthenticateUseCase
    extends UseCase<LoginModel, UserAuthenticateParams> {
  final IAuthRepository _repository;

  UserAuthenticateUseCase(this._repository);

  @override
  Future<Result<LoginModel>> call(UserAuthenticateParams params) {
    final phoneCountry = _normalizeCountryCode(params.phoneCountry);
    return _repository.userAuthenticateLogin(
      phoneNumber: params.phoneNumber,
      phoneCountry: phoneCountry,
      otpValue: params.otpValue,
    );
  }

  String _normalizeCountryCode(String code) {
    return code.startsWith('+') ? code : '+$code';
  }
}

class UserAuthenticateParams extends Equatable {
  final String phoneNumber;
  final String phoneCountry;
  final String otpValue;

  const UserAuthenticateParams({
    required this.phoneNumber,
    required this.phoneCountry,
    required this.otpValue,
  });

  @override
  List<Object?> get props => [phoneNumber, phoneCountry, otpValue];
}
