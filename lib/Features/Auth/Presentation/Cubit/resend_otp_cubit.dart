import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/resend_otp_use_case.dart';

abstract class ResendOtpState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ResendOtpInitial extends ResendOtpState {}

class ResendOtpLoading extends ResendOtpState {}

class ResendOtpSuccess extends ResendOtpState {
  final String? otpValue;
  ResendOtpSuccess(this.otpValue);
  @override
  List<Object?> get props => [otpValue];
}

class ResendOtpFailure extends ResendOtpState {
  final String error;
  ResendOtpFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class AuthResendOtpCubit extends Cubit<ResendOtpState> {
  final ResendOtpUseCase _resendOtpUseCase;

  AuthResendOtpCubit(this._resendOtpUseCase) : super(ResendOtpInitial());

  Future<void> resendOtp({
    required String phone,
    required String phoneCountry,
  }) async {
    try {
      emit(ResendOtpLoading());
      final result = await _resendOtpUseCase(
        ResendOtpParams(phone: phone, phoneCountry: phoneCountry),
      );

      switch (result) {
        case Success(:final data):
          final otpValue = data.rawData?['data']?['otp_value']?.toString();
          emit(ResendOtpSuccess(otpValue));
        case Failure(:final exception):
          emit(ResendOtpFailure(exception.message));
      }
    } catch (e) {
      emit(ResendOtpFailure('Something went wrong'));
    }
  }

  void resetState() {
    emit(ResendOtpInitial());
  }
}
