import 'package:riden_user_app/Core/Network/api_response_mixin.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Data/Datasources/auth_remote_data_source.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/auth_response.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/check_email.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/check_mobile.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Repositories/i_auth_repository.dart';

/// Concrete implementation of [IAuthRepository].
///
/// Maps raw API responses from [AuthRemoteDataSource] to typed domain
/// entities and wraps them in [Result<T>].
class AuthRepository with ApiResponseMixin implements IAuthRepository {
  final AuthRemoteDataSource _dataSource;

  AuthRepository(this._dataSource);

  @override
  Future<Result<LoginModel>> login({
    required String phoneNumber,
    required String phoneCountry,
  }) async {
    final result = await _dataSource.sendLoginOtp(
      phoneNumber: phoneNumber,
      phoneCountry: phoneCountry,
    );
    return _mapToLoginModel(result);
  }

  @override
  Future<Result<LoginModel>> userAuthenticateLogin({
    required String phoneNumber,
    required String phoneCountry,
    required String otpValue,
  }) async {
    final result = await _dataSource.userMobileLogin(
      phoneNumber: phoneNumber,
      phoneCountry: phoneCountry,
      otpValue: otpValue,
    );
    return _mapToLoginModel(result);
  }

  @override
  Future<Result<LoginModel>> signUp({
    required String name,
    required String phoneNumber,
    required String email,
    required String phoneCountry,
    required String defaultCountry,
  }) async {
    final result = await _dataSource.registerUser(
      name: name,
      phoneNumber: phoneNumber,
      email: email,
      phoneCountry: phoneCountry,
      defaultCountry: defaultCountry,
    );
    return _mapToLoginModel(result);
  }

  @override
  Future<Result<CheckEmail>> changeEmail({required String email}) async {
    final result = await _dataSource.checkEmail(email: email);
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(CheckEmail.fromJson(data))
          : apiFailure(data, fallbackMessage: 'Failed to check email'),
      Failure(:final exception) => Failure(exception),
    };
  }

  @override
  Future<Result<LoginModel>> confirmEmailChange({
    required String otp,
    required String email,
  }) async {
    final result = await _dataSource.changeEmail(otp: otp, email: email);
    return _mapToLoginModel(result);
  }

  @override
  Future<Result<AuthResponse>> resendEmailOtpForChange(
      Map<String, dynamic> data) async {
    final result = await _dataSource.resendEmailOtpForChange(data);
    return switch (result) {
      Success(:final data) => Success(AuthResponse.fromJson(data)),
      Failure(:final exception) => Failure(exception),
    };
  }

  @override
  Future<Result<LoginModel>> otpVerify({
    required String phone,
    required String otpValue,
    required String countryCode,
    String? email,
    String? resetToken,
    String? defaultCountry,
  }) async {
    final result = await _dataSource.otpVerification(
      phone: phone,
      otpValue: otpValue,
      countryCode: countryCode,
    );
    return _mapToLoginModel(result);
  }

  @override
  Future<Result<AuthResponse>> resendOtp({
    required String phone,
    required String phoneCountry,
  }) async {
    final result = await _dataSource.resendOtp(
      phone: phone,
      phoneCountry: phoneCountry,
    );
    return switch (result) {
      Success(:final data) => Success(AuthResponse.fromJson(data)),
      Failure(:final exception) => Failure(exception),
    };
  }

  @override
  Future<Result<LoginModel>> socialLogin({
    required String displayName,
    required String email,
    required String id,
    required String profileImage,
    required String loginType,
    required String identityToken,
    required String authorizationCode,
  }) async {
    final result = await _dataSource.socialLogin(
      displayName: displayName,
      email: email,
      id: id,
      profileImage: profileImage,
      loginType: loginType,
      identityToken: identityToken,
      authorizationCode: authorizationCode,
    );
    return _mapToLoginModel(result);
  }

  @override
  Future<Result<CheckMobileModel>> changePhone({
    required String phone,
    required String countryCode,
    required String defaultCode,
  }) async {
    final result = await _dataSource.checkMobileNumber(
      phone: phone,
      countryCode: countryCode,
      defaultCode: defaultCode,
    );
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(CheckMobileModel.fromJson(data))
          : apiFailure(data, fallbackMessage: 'Failed to check phone'),
      Failure(:final exception) => Failure(exception),
    };
  }

  @override
  Future<Result<LoginModel>> confirmPhoneChange({
    required String number,
    required String countryCode,
    required String otp,
    required String defaultCountry,
  }) async {
    final result = await _dataSource.changeMobileNumber(
      number: number,
      countryCode: countryCode,
      otp: otp,
      defaultCountry: defaultCountry,
    );
    return _mapToLoginModel(result);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Result<LoginModel> _mapToLoginModel(Result<Map<String, dynamic>> result) {
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(LoginModel.fromJson(data))
          : apiFailure(data, fallbackMessage: 'Request failed'),
      Failure(:final exception) => Failure(exception),
    };
  }
}
