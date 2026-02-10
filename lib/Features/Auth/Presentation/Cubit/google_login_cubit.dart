import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riden_user_app/Core/Extensions/Helper/push_notifications.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/check_mobile.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/change_phone_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/social_login_use_case.dart';

abstract class GoogleLoginState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GoogleInitial extends GoogleLoginState {}

class GoogleLoading extends GoogleLoginState {}

class GoogleLoginSucess extends GoogleLoginState {
  @override
  List<Object?> get props => [];
}

class GoogleLoginFailure extends GoogleLoginState {
  final String error;
  GoogleLoginFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class AddPhoneNumberState extends GoogleLoginState {
  final LoginModel loginModel;

  AddPhoneNumberState(this.loginModel);

  @override
  List<Object?> get props => [loginModel];
}

class GoogleUpdatePhoneSuccess extends GoogleLoginState {
  final CheckMobileModel checkMobileModel;

  GoogleUpdatePhoneSuccess(this.checkMobileModel);

  @override
  List<Object?> get props => [checkMobileModel];
}

class GoogleCheckLoadingState extends GoogleLoginState {}

class GoogleCheckFailureState extends GoogleLoginState {
  final String error;

  GoogleCheckFailureState(this.error);

  @override
  List<Object?> get props => [error];
}

class GoogleLoginCubit extends Cubit<GoogleLoginState> {
  final SocialLoginUseCase _socialLoginUseCase;
  final ChangePhoneUseCase _changePhoneUseCase;
  final SessionManager _sessionManager;
  final StorageService _storage;

  GoogleLoginCubit(
    this._socialLoginUseCase,
    this._changePhoneUseCase,
    this._sessionManager,
    this._storage,
  ) : super(GoogleInitial());

  Future<void> googleLogin() async {
    final GoogleSignIn googleSignIn = GoogleSignIn(
      scopes: ['email', 'profile'],
    );

    await googleSignIn.signOut();
    try {
      emit(GoogleLoading());

      var result = await googleSignIn.signIn();
      if (result != null) {
        GoogleSignInAuthentication? googleAuth = await result.authentication;
        OAuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        UserCredential userCredential =
            await FirebaseAuth.instance.signInWithCredential(credential);
        User? firebaseUser = userCredential.user;
        if (firebaseUser != null) {
          final response = await _socialLoginUseCase(SocialLoginParams(
            displayName: result.displayName ?? '',
            email: result.email,
            id: result.id,
            profileImage: result.photoUrl ?? '',
            loginType: 'google',
          ));

          switch (response) {
            case Success(:final data):
              _sessionManager.setUserToken(data.data?.token ?? '');
              _sessionManager.setLoginModel(data);
              _storage.putBool('Remember', true);
              _storage.putBool('Firstuser', true);
              getFCMToken();

              if (data.data?.phone == null) {
                emit(AddPhoneNumberState(data));
              } else {
                emit(GoogleLoginSucess());
              }
            case Failure(:final exception):
              emit(GoogleLoginFailure(exception.message));
          }
        }
      } else {
        emit(GoogleInitial());
      }
    } catch (error) {
      emit(GoogleLoginFailure(error.toString()));
    }
  }

  Future<void> updatePhonePhone({
    required String phone,
    required String countryCode,
    required String defaultCode,
  }) async {
    try {
      emit(GoogleCheckLoadingState());
      final result = await _changePhoneUseCase(ChangePhoneParams(
        phone: phone,
        countryCode: countryCode,
        defaultCode: defaultCode,
      ));

      switch (result) {
        case Success(:final data):
          emit(GoogleUpdatePhoneSuccess(data));
        case Failure(:final exception):
          emit(GoogleCheckFailureState(exception.message));
      }
    } catch (e) {
      emit(GoogleCheckFailureState('Failed to check host status.'));
    }
  }

  void resetState() {
    emit(GoogleInitial());
  }
}
