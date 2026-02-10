import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/user_authenticate_use_case.dart';

abstract class AuthUserAuthenticateState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UserInitial extends AuthUserAuthenticateState {}

class UserLoading extends AuthUserAuthenticateState {}

class UserSucesss extends AuthUserAuthenticateState {
  final LoginModel loginModel;
  UserSucesss(this.loginModel);
  @override
  List<Object?> get props => [loginModel];
}

class UserFailure extends AuthUserAuthenticateState {
  final String error;
  UserFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class AuthUserAuthenticateCubit extends Cubit<AuthUserAuthenticateState> {
  final UserAuthenticateUseCase _authenticateUseCase;
  final SessionManager _sessionManager;
  final StorageService _storage;

  AuthUserAuthenticateCubit(
    this._authenticateUseCase,
    this._sessionManager,
    this._storage,
  ) : super(UserInitial());

  Future<void> userAuthenticate({
    required String phoneNumber,
    required String phoneCountry,
    required String otpValue,
  }) async {
    try {
      emit(UserLoading());
      final result = await _authenticateUseCase(UserAuthenticateParams(
        phoneNumber: phoneNumber,
        phoneCountry: phoneCountry,
        otpValue: otpValue,
      ));

      switch (result) {
        case Success(:final data):
          await _storage.putBool('Remember', true);
          await _storage.putBool('Firstuser', true);

          _sessionManager.setSession(
            userToken: data.data?.token ?? '',
            bearerToken: _sessionManager.bearerToken,
            user: data,
          );

          // Persist user data for offline access
          await _storage.putString('UserData', jsonEncode(data.toJson()));

          emit(UserSucesss(data));
        case Failure(:final exception):
          emit(UserFailure(exception.message));
      }
    } catch (e) {
      emit(UserFailure('Something went wrong: $e'));
    }
  }

  void resetState() {
    emit(UserInitial());
  }
}

// ---------------------------------------------------------------------------
// SetCountryCubit — kept here for backward compat (used by many screens)
// ---------------------------------------------------------------------------

class SetCountryState extends Equatable {
  final String dialCode;
  final String countryCode;

  const SetCountryState({
    required this.dialCode,
    required this.countryCode,
  });

  SetCountryState copyWith({String? dialCode, String? countryCode}) {
    return SetCountryState(
      dialCode: dialCode ?? this.dialCode,
      countryCode: countryCode ?? this.countryCode,
    );
  }

  @override
  List<Object?> get props => [dialCode, countryCode];
}

class SetCountryCubit extends Cubit<SetCountryState> {
  SetCountryCubit()
      : super(SetCountryState(
          dialCode: selectedCountry,
          countryCode: defaultCountry,
        ));

  void setCountry({required String dialCode, required String countryCode}) {
    emit(SetCountryState(dialCode: dialCode, countryCode: countryCode));
  }

  void reset() {}
  void clear() {
    emit(SetCountryState(
        dialCode: selectedCountry, countryCode: defaultCountry));
  }
}
