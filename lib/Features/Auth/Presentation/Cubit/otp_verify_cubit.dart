import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/change_phone_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/verify_otp_use_case.dart';

abstract class OtpVerifyState extends Equatable {
  @override
  List<Object?> get props => [];
}

class OtpInitial extends OtpVerifyState {}

class OtpLoading extends OtpVerifyState {}

class OtpSuccess extends OtpVerifyState {
  final LoginModel loginModel;
  final String? successMessage;
  OtpSuccess(this.loginModel, {this.successMessage});
  @override
  List<Object?> get props => [loginModel, successMessage];
}

class OtpFailure extends OtpVerifyState {
  final String error;
  OtpFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class AuthOtpVerifyCubit extends Cubit<OtpVerifyState> {
  final VerifyOtpUseCase _verifyOtpUseCase;
  final ConfirmPhoneChangeUseCase _confirmPhoneChangeUseCase;
  final SessionManager _sessionManager;
  final StorageService _storage;

  AuthOtpVerifyCubit(
    this._verifyOtpUseCase,
    this._confirmPhoneChangeUseCase,
    this._sessionManager,
    this._storage,
  ) : super(OtpInitial());

  Future<void> otpVerification({
    required String phone,
    required String otpValue,
    required String countryCode,
    String? email,
    String? resetToken,
    String? defaultCountry,
    bool changeMobile = false,
    bool loginWithGoogle = false,
  }) async {
    try {
      emit(OtpLoading());

      if (changeMobile || loginWithGoogle) {
        final result = await _confirmPhoneChangeUseCase(
          ConfirmPhoneChangeParams(
            number: phone,
            countryCode: countryCode,
            otp: otpValue,
            defaultCountry: defaultCountry ?? '',
          ),
        );
        _handleResult(result);
      } else {
        final result = await _verifyOtpUseCase(
          VerifyOtpParams(
            phone: phone,
            otpValue: otpValue,
            countryCode: countryCode,
            email: email,
            resetToken: resetToken,
            defaultCountry: defaultCountry,
          ),
        );

        switch (result) {
          case Success(:final data):
            await _storage.putBool('Remember', true);
            await _storage.putBool('Firstuser', true);

            _sessionManager.setSession(
              userToken: data.data?.token ?? '',
              bearerToken: _sessionManager.bearerToken,
              user: data,
            );

            await _storage.putString('UserData', jsonEncode(data.toJson()));

            emit(OtpSuccess(data, successMessage: data.message));
          case Failure(:final exception):
            emit(OtpFailure(exception.message));
        }
      }
    } catch (e) {
      emit(OtpFailure('Something went wrong: $e'));
    }
  }

  void _handleResult(Result<LoginModel> result) {
    switch (result) {
      case Success(:final data):
        _sessionManager.setLoginModel(data);
        _storage.putString('UserData', jsonEncode(data.toJson()));
        emit(OtpSuccess(data, successMessage: data.message));
      case Failure(:final exception):
        emit(OtpFailure(exception.message));
    }
  }

  void resetState() {
    emit(OtpInitial());
  }
}
