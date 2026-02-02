import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ride_on/core/session/session_manager.dart';
import 'package:ride_on/core/storage/storage_service.dart';
import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/features/auth/domain/entities/check_mobile.dart';
import 'package:ride_on/features/auth/domain/entities/login_data.dart';
import 'package:ride_on/features/auth/domain/usecases/change_phone_use_case.dart';
import 'package:ride_on/features/auth/domain/usecases/social_login_use_case.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

abstract class AppleLoginState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AppleLoginInitial extends AppleLoginState {}

class AppleLoginLoading extends AppleLoginState {}

class AppleLoginSuccess extends AppleLoginState {
  final LoginModel loginModel;

  AppleLoginSuccess(this.loginModel);

  @override
  List<Object?> get props => [loginModel];
}

class AppleLoginFailure extends AppleLoginState {
  final String error;

  AppleLoginFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class AddPhoneNumberAppleState extends AppleLoginState {
  final LoginModel loginModel;

  AddPhoneNumberAppleState(this.loginModel);

  @override
  List<Object?> get props => [loginModel];
}

class AppleUpdatePhoneSuccess extends AppleLoginState {
  final CheckMobileModel checkMobileModel;
  final Map<String, dynamic>? changeMobiles;

  AppleUpdatePhoneSuccess(this.checkMobileModel, this.changeMobiles);

  @override
  List<Object?> get props => [checkMobileModel, changeMobiles];
}

class AppleCheckLoadingState extends AppleLoginState {}

class AppleCheckFailureState extends AppleLoginState {
  final String error;

  AppleCheckFailureState(this.error);

  @override
  List<Object?> get props => [error];
}

class AppleLoginCubit extends Cubit<AppleLoginState> {
  final SocialLoginUseCase _socialLoginUseCase;
  final ChangePhoneUseCase _changePhoneUseCase;
  final SessionManager _sessionManager;
  final StorageService _storage;

  AppleLoginCubit(
    this._socialLoginUseCase,
    this._changePhoneUseCase,
    this._sessionManager,
    this._storage,
  ) : super(AppleLoginInitial());

  Future<void> appleLogin() async {
    try {
      emit(AppleLoginLoading());
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      var name = credential.givenName ?? '';
      var email = credential.email ?? '';

      final result = await _socialLoginUseCase(SocialLoginParams(
        displayName: name,
        email: email,
        id: credential.userIdentifier!,
        profileImage: '',
        loginType: 'apple',
        identityToken: credential.identityToken!,
        authorizationCode: credential.authorizationCode,
      ));

      switch (result) {
        case Success(:final data):
          _sessionManager.setUserToken(data.data?.token ?? '');
          _sessionManager.setLoginModel(data);
          _sessionManager.setSocialEmail(data.data?.email ?? '');
          _sessionManager.setSocialFirstName(data.data?.firstName ?? '');
          _sessionManager.setSocialLastName(data.data?.lastName ?? '');
          _storage.putBool('Remember', true);
          _storage.putBool('Firstuser', true);

          if (data.data?.phone == null) {
            emit(AddPhoneNumberAppleState(data));
          } else {
            emit(AppleLoginSuccess(data));
          }
        case Failure(:final exception):
          emit(AppleLoginFailure(exception.message));
      }
    } catch (e) {
      emit(AppleLoginFailure(e.toString()));
    }
  }

  Future<void> updatePhonePhone({
    required String phone,
    required String countryCode,
    required String defaultCode,
  }) async {
    try {
      emit(AppleCheckLoadingState());
      final result = await _changePhoneUseCase(ChangePhoneParams(
        phone: phone,
        countryCode: countryCode,
        defaultCode: defaultCode,
      ));

      switch (result) {
        case Success(:final data):
          final map = <String, dynamic>{
            'phone': phone,
            'phone_country': countryCode,
            'first_name': _sessionManager.socialFirstName,
            'last_name': _sessionManager.socialLastName,
            'email': _sessionManager.socialEmail,
            'default_country': defaultCode,
          };
          emit(AppleUpdatePhoneSuccess(data, map));
        case Failure(:final exception):
          emit(AppleCheckFailureState(exception.message));
      }
    } catch (e) {
      emit(AppleCheckFailureState('Failed to check host status.'));
    }
  }

  void resetState() {
    emit(AppleLoginInitial());
  }
}
