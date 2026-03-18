import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/sign_up_use_case.dart';

abstract class AuthSignUpState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SignUpInitial extends AuthSignUpState {}

class SignUpLoading extends AuthSignUpState {}

class SignUpSuccess extends AuthSignUpState {
  final LoginModel loginModel;
  SignUpSuccess(this.loginModel);
  @override
  List<Object?> get props => [loginModel];
}

class SignUpFailure extends AuthSignUpState {
  final String error;
  SignUpFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class AuthSignUpCubit extends Cubit<AuthSignUpState> {
  final SignUpUseCase _signUpUseCase;
  final SessionManager _sessionManager;

  AuthSignUpCubit(this._signUpUseCase, this._sessionManager)
      : super(SignUpInitial());

  Future<void> signUp({
    required String name,
    required String phoneNumber,
    required String email,
    required String phoneCountry,
    required String defaultCountry,
  }) async {
    try {
      emit(SignUpLoading());
      final result = await _signUpUseCase(SignUpParams(
        name: name,
        phoneNumber: phoneNumber,
        email: email,
        phoneCountry: phoneCountry,
        defaultCountry: defaultCountry,
      ));

      switch (result) {
        case Success(:final data):
          if (data.data != null) {
            _sessionManager.setUserToken(data.data!.token ?? '');
            _sessionManager.setLoginModel(data);
          }
          emit(SignUpSuccess(data));
        case Failure(:final exception):
          emit(SignUpFailure(exception.message));
      }
    } catch (e) {
      emit(SignUpFailure('Something went wrong'));
    }
  }

  void resetState() {
    emit(SignUpInitial());
  }
}
