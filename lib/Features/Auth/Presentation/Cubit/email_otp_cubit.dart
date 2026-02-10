import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/change_email_use_case.dart';

abstract class EmailOtpState extends Equatable {
  @override
  List<Object?> get props => [];
}

class EmailOtpInitial extends EmailOtpState {}

class EmailOtpLoading extends EmailOtpState {}

class EmailOtpFailed extends EmailOtpState {
  final String error;

  EmailOtpFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class ResendEmailOtpSuccess extends EmailOtpState {
  final String otp;

  ResendEmailOtpSuccess(this.otp);
  @override
  List<Object?> get props => [otp];
}

class OtpSuccessForChangeEmailSate extends EmailOtpState {
  final LoginModel loginModel;

  OtpSuccessForChangeEmailSate(this.loginModel);
  @override
  List<Object?> get props => [loginModel];
}

class EmailOtpCubit extends Cubit<EmailOtpState> {
  final ConfirmEmailChangeUseCase _confirmEmailChangeUseCase;
  final ResendEmailOtpUseCase _resendEmailOtpUseCase;
  final SessionManager _sessionManager;

  EmailOtpCubit(
    this._confirmEmailChangeUseCase,
    this._resendEmailOtpUseCase,
    this._sessionManager,
  ) : super(EmailOtpInitial());

  Future<void> emailOtpVerifyForChangeEmail({
    required String email,
    required String otp,
  }) async {
    try {
      emit(EmailOtpLoading());
      final result = await _confirmEmailChangeUseCase(
        ConfirmEmailChangeParams(otp: otp, email: email),
      );

      switch (result) {
        case Success(:final data):
          _sessionManager.setLoginModel(data);
          emit(OtpSuccessForChangeEmailSate(data));
        case Failure(:final exception):
          emit(EmailOtpFailed(exception.message));
      }
    } catch (e) {
      emit(EmailOtpFailed('Something went wrong'));
    }
  }

  Future<void> resendOtpForChangeEmail(Map<String, dynamic> data) async {
    try {
      emit(EmailOtpLoading());
      final result = await _resendEmailOtpUseCase(data);

      switch (result) {
        case Success(:final data):
          emit(ResendEmailOtpSuccess(
            data.rawData?['data']?['reset_token']?.toString() ?? '',
          ));
        case Failure(:final exception):
          emit(EmailOtpFailed(exception.message));
      }
    } catch (e) {
      emit(EmailOtpFailed('Something went wrong'));
    }
  }

  void clear() {
    emit(EmailOtpInitial());
  }
}
