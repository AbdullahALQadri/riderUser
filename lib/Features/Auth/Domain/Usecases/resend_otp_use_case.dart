import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/auth_response.dart';
import 'package:riden_user_app/Features/Auth/Domain/Repositories/i_auth_repository.dart';

/// Resend OTP for phone verification.
class ResendOtpUseCase extends UseCase<AuthResponse, ResendOtpParams> {
  final IAuthRepository _repository;

  ResendOtpUseCase(this._repository);

  @override
  Future<Result<AuthResponse>> call(ResendOtpParams params) {
    final phoneCountry = _normalizeCountryCode(params.phoneCountry);
    return _repository.resendOtp(
      phone: params.phone,
      phoneCountry: phoneCountry,
    );
  }

  String _normalizeCountryCode(String code) {
    return code.startsWith('+') ? code : '+$code';
  }
}

class ResendOtpParams extends Equatable {
  final String phone;
  final String phoneCountry;

  const ResendOtpParams({
    required this.phone,
    required this.phoneCountry,
  });

  @override
  List<Object?> get props => [phone, phoneCountry];
}
