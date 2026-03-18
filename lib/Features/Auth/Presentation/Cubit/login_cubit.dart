import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/login_use_case.dart';

abstract class AuthLoginState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoginInitial extends AuthLoginState {}

class LoginLoading extends AuthLoginState {}

class LoginSuccess extends AuthLoginState {
  final LoginModel loginModel;
  LoginSuccess(this.loginModel);
  @override
  List<Object?> get props => [loginModel];
}

class LoginFailure extends AuthLoginState {
  final String error;
  LoginFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class LoginCloseLoading extends AuthLoginState {}

class AuthLoginCubit extends Cubit<AuthLoginState> {
  final LoginUseCase _loginUseCase;
  final SessionManager _sessionManager;

  AuthLoginCubit(this._loginUseCase, this._sessionManager)
      : super(LoginInitial());

  Future<void> login({
    required String phoneNumber,
    required String phoneCountry,
  }) async {
    try {
      emit(LoginLoading());
      final result = await _loginUseCase(
        LoginParams(phoneNumber: phoneNumber, phoneCountry: phoneCountry),
      );

      switch (result) {
        case Success(:final data):
          if (data.data != null) {
            _sessionManager.setUserToken(data.data!.token ?? '');
            _sessionManager.setLoginModel(data);
          }
          emit(LoginSuccess(data));
        case Failure(:final exception):
          emit(LoginFailure(exception.message));
      }
    } catch (e) {
      emit(LoginFailure('Something went wrong: $e'));
    }
  }

  void resetState() {
    emit(LoginInitial());
  }
}
