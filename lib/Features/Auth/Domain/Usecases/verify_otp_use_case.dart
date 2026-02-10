import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Repositories/i_auth_repository.dart';

/// Verifies an OTP code for phone authentication.
class VerifyOtpUseCase extends UseCase<LoginModel, VerifyOtpParams> {
  final IAuthRepository _repository;

  VerifyOtpUseCase(this._repository);

  @override
  Future<Result<LoginModel>> call(VerifyOtpParams params) {
    final countryCode = _normalizeCountryCode(params.countryCode);
    return _repository.otpVerify(
      phone: params.phone,
      otpValue: params.otpValue,
      countryCode: countryCode,
      email: params.email,
      resetToken: params.resetToken,
      defaultCountry: params.defaultCountry,
    );
  }

  String _normalizeCountryCode(String code) {
    return code.startsWith('+') ? code : '+$code';
  }
}

class VerifyOtpParams extends Equatable {
  final String phone;
  final String otpValue;
  final String countryCode;
  final String? email;
  final String? resetToken;
  final String? defaultCountry;

  const VerifyOtpParams({
    required this.phone,
    required this.otpValue,
    required this.countryCode,
    this.email,
    this.resetToken,
    this.defaultCountry,
  });

  @override
  List<Object?> get props =>
      [phone, otpValue, countryCode, email, resetToken, defaultCountry];
}
