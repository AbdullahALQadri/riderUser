import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/check_mobile.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Repositories/i_auth_repository.dart';

/// Check phone number availability before changing.
class ChangePhoneUseCase extends UseCase<CheckMobileModel, ChangePhoneParams> {
  final IAuthRepository _repository;

  ChangePhoneUseCase(this._repository);

  @override
  Future<Result<CheckMobileModel>> call(ChangePhoneParams params) {
    final countryCode = _normalizeCountryCode(params.countryCode);
    return _repository.changePhone(
      phone: params.phone,
      countryCode: countryCode,
      defaultCode: params.defaultCode,
    );
  }

  String _normalizeCountryCode(String code) {
    return code.startsWith('+') ? code : '+$code';
  }
}

class ChangePhoneParams extends Equatable {
  final String phone;
  final String countryCode;
  final String defaultCode;

  const ChangePhoneParams({
    required this.phone,
    required this.countryCode,
    required this.defaultCode,
  });

  @override
  List<Object?> get props => [phone, countryCode, defaultCode];
}

/// Confirm phone number change with OTP.
class ConfirmPhoneChangeUseCase
    extends UseCase<LoginModel, ConfirmPhoneChangeParams> {
  final IAuthRepository _repository;

  ConfirmPhoneChangeUseCase(this._repository);

  @override
  Future<Result<LoginModel>> call(ConfirmPhoneChangeParams params) {
    final countryCode = _normalizeCountryCode(params.countryCode);
    return _repository.confirmPhoneChange(
      number: params.number,
      countryCode: countryCode,
      otp: params.otp,
      defaultCountry: params.defaultCountry,
    );
  }

  String _normalizeCountryCode(String code) {
    return code.startsWith('+') ? code : '+$code';
  }
}

class ConfirmPhoneChangeParams extends Equatable {
  final String number;
  final String countryCode;
  final String otp;
  final String defaultCountry;

  const ConfirmPhoneChangeParams({
    required this.number,
    required this.countryCode,
    required this.otp,
    required this.defaultCountry,
  });

  @override
  List<Object?> get props => [number, countryCode, otp, defaultCountry];
}
