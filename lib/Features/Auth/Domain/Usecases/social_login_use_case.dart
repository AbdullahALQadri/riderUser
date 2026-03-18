import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Auth/Domain/Repositories/i_auth_repository.dart';

/// Handles social login (Google / Apple).
class SocialLoginUseCase extends UseCase<LoginModel, SocialLoginParams> {
  final IAuthRepository _repository;

  SocialLoginUseCase(this._repository);

  @override
  Future<Result<LoginModel>> call(SocialLoginParams params) {
    return _repository.socialLogin(
      displayName: params.displayName,
      email: params.email,
      id: params.id,
      profileImage: params.profileImage,
      loginType: params.loginType,
      identityToken: params.identityToken,
      authorizationCode: params.authorizationCode,
    );
  }
}

class SocialLoginParams extends Equatable {
  final String displayName;
  final String email;
  final String id;
  final String profileImage;
  final String loginType;
  final String identityToken;
  final String authorizationCode;

  const SocialLoginParams({
    required this.displayName,
    required this.email,
    required this.id,
    required this.profileImage,
    required this.loginType,
    this.identityToken = '',
    this.authorizationCode = '',
  });

  @override
  List<Object?> get props => [
        displayName,
        email,
        id,
        profileImage,
        loginType,
        identityToken,
        authorizationCode
      ];
}
