import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/auth_response.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/check_email.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/check_mobile.dart';

/// Abstract contract for authentication data operations.
///
/// No [BuildContext] parameters. All methods return [Result<T>] for
/// typed error handling. Implemented by [AuthRepository] in the data layer.
abstract class IAuthRepository {
  /// Send OTP to the given phone number for login.
  Future<Result<LoginModel>> login({
    required String phoneNumber,
    required String phoneCountry,
  });

  /// Authenticate user with phone + OTP (mobile login).
  Future<Result<LoginModel>> userAuthenticateLogin({
    required String phoneNumber,
    required String phoneCountry,
    required String otpValue,
  });

  /// Register a new user.
  Future<Result<LoginModel>> signUp({
    required String name,
    required String phoneNumber,
    required String email,
    required String phoneCountry,
    required String defaultCountry,
  });

  /// Check email availability before changing.
  Future<Result<CheckEmail>> changeEmail({required String email});

  /// Confirm email change with OTP.
  Future<Result<LoginModel>> confirmEmailChange({
    required String otp,
    required String email,
  });

  /// Resend OTP for email change.
  Future<Result<AuthResponse>> resendEmailOtpForChange(
      Map<String, dynamic> data);

  /// Verify OTP (generic — signup, password reset, etc.).
  Future<Result<LoginModel>> otpVerify({
    required String phone,
    required String otpValue,
    required String countryCode,
    String? email,
    String? resetToken,
    String? defaultCountry,
  });

  /// Resend OTP for phone verification.
  Future<Result<AuthResponse>> resendOtp({
    required String phone,
    required String phoneCountry,
  });

  /// Social login (Google / Apple).
  Future<Result<LoginModel>> socialLogin({
    required String displayName,
    required String email,
    required String id,
    required String profileImage,
    required String loginType,
    required String identityToken,
    required String authorizationCode,
  });

  /// Check phone number availability (before changing).
  Future<Result<CheckMobileModel>> changePhone({
    required String phone,
    required String countryCode,
    required String defaultCode,
  });

  /// Confirm phone number change with OTP.
  Future<Result<LoginModel>> confirmPhoneChange({
    required String number,
    required String countryCode,
    required String otp,
    required String defaultCountry,
  });
}
