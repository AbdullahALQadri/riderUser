import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/check_email.dart';
import 'package:riden_user_app/Features/Auth/Domain/Repositories/i_auth_repository.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/auth_response.dart';

/// Check email availability before changing.
class ChangeEmailUseCase extends UseCase<CheckEmail, ChangeEmailParams> {
  final IAuthRepository _repository;

  ChangeEmailUseCase(this._repository);

  @override
  Future<Result<CheckEmail>> call(ChangeEmailParams params) {
    return _repository.changeEmail(email: params.email);
  }
}

class ChangeEmailParams extends Equatable {
  final String email;

  const ChangeEmailParams({required this.email});

  @override
  List<Object?> get props => [email];
}

/// Confirm email change with OTP.
class ConfirmEmailChangeUseCase
    extends UseCase<LoginModel, ConfirmEmailChangeParams> {
  final IAuthRepository _repository;

  ConfirmEmailChangeUseCase(this._repository);

  @override
  Future<Result<LoginModel>> call(ConfirmEmailChangeParams params) {
    return _repository.confirmEmailChange(
      otp: params.otp,
      email: params.email,
    );
  }
}

class ConfirmEmailChangeParams extends Equatable {
  final String otp;
  final String email;

  const ConfirmEmailChangeParams({required this.otp, required this.email});

  @override
  List<Object?> get props => [otp, email];
}

/// Resend OTP for email change.
class ResendEmailOtpUseCase
    extends UseCase<AuthResponse, Map<String, dynamic>> {
  final IAuthRepository _repository;

  ResendEmailOtpUseCase(this._repository);

  @override
  Future<Result<AuthResponse>> call(Map<String, dynamic> params) {
    return _repository.resendEmailOtpForChange(params);
  }
}
