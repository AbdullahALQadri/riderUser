import 'package:riden_user_app/Core/Network/api_client.dart';
import 'package:riden_user_app/Config/Constants/app_config.dart';
import 'package:riden_user_app/Core/Types/result.dart';

/// Raw HTTP calls for auth endpoints via [ApiClient].
///
/// Returns raw [Map<String, dynamic>] responses. The repository layer
/// is responsible for mapping these to domain entities and wrapping
/// in [Result<T>].
class AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> sendLoginOtp({
    required String phoneNumber,
    required String phoneCountry,
  }) {
    return _apiClient.post(Config.sendMobileLoginOtp, {
      'phone': phoneNumber,
      'phone_country': phoneCountry,
    });
  }

  Future<Result<Map<String, dynamic>>> userMobileLogin({
    required String phoneNumber,
    required String phoneCountry,
    required String otpValue,
  }) {
    return _apiClient.post(Config.userMobileLogin, {
      'phone': phoneNumber,
      'phone_country': phoneCountry,
      'otp_value': otpValue,
    });
  }

  Future<Result<Map<String, dynamic>>> registerUser({
    required String name,
    required String phoneNumber,
    required String email,
    required String phoneCountry,
    required String defaultCountry,
  }) {
    return _apiClient.post(Config.registerUser, {
      'first_name': name,
      'phone': phoneNumber,
      'email': email,
      'phone_country': phoneCountry,
      'default_country': defaultCountry,
    });
  }

  Future<Result<Map<String, dynamic>>> checkEmail({required String email}) {
    return _apiClient.post(Config.checkEmail, {'email': email});
  }

  Future<Result<Map<String, dynamic>>> changeEmail({
    required String otp,
    required String email,
  }) {
    return _apiClient.post(Config.changeEmail, {
      'email': email,
      'otp_value': otp,
    });
  }

  Future<Result<Map<String, dynamic>>> resendEmailOtpForChange(
      Map<String, dynamic> data) {
    return _apiClient.post(Config.resendTokenEmailChange, data);
  }

  Future<Result<Map<String, dynamic>>> otpVerification({
    required String phone,
    required String otpValue,
    required String countryCode,
  }) {
    return _apiClient.post(Config.otpVerification, {
      'phone': phone,
      'otp_value': otpValue,
      'phone_country': countryCode,
    });
  }

  Future<Result<Map<String, dynamic>>> resendOtp({
    required String phone,
    required String phoneCountry,
  }) {
    return _apiClient.post(Config.resendOtp, {
      'phone': phone,
      'phone_country': phoneCountry,
    });
  }

  Future<Result<Map<String, dynamic>>> socialLogin({
    required String displayName,
    required String email,
    required String id,
    required String profileImage,
    required String loginType,
    required String identityToken,
    required String authorizationCode,
  }) {
    return _apiClient.post(Config.socialLogin, {
      'displayName': displayName,
      'email': email,
      'id': id,
      'profile_image': profileImage,
      'login_type': loginType,
      'identityToken': identityToken,
      'authorizationCode': authorizationCode,
    });
  }

  Future<Result<Map<String, dynamic>>> checkMobileNumber({
    required String phone,
    required String countryCode,
    required String defaultCode,
  }) {
    return _apiClient.post(Config.checkMobileNumber, {
      'phone': phone,
      'phone_country': countryCode,
      'default_country': defaultCode,
    });
  }

  Future<Result<Map<String, dynamic>>> changeMobileNumber({
    required String number,
    required String countryCode,
    required String otp,
    required String defaultCountry,
  }) {
    return _apiClient.post(Config.changeMobileNumber, {
      'phone': number,
      'phone_country': countryCode,
      'otp_value': otp,
      'default_country': defaultCountry,
    });
  }
}
