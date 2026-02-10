import 'package:riden_user_app/Core/Network/api_response_mixin.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Home/Domain/Entities/general_data.dart';
import 'package:riden_user_app/Features/Profile/Data/Datasources/profile_remote_data_source.dart';
import 'package:riden_user_app/Features/Profile/Domain/Repositories/i_profile_repository.dart';
import 'package:riden_user_app/Features/Profile/Domain/Entities/static_data.dart';

class ProfileRepository with ApiResponseMixin implements IProfileRepository {
  final ProfileRemoteDataSource _dataSource;

  ProfileRepository(this._dataSource);

  @override
  Future<Result<LoginModel>> editProfile({
    required Map<String, dynamic> postData,
  }) async {
    final result = await _dataSource.editProfile(postData);
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(LoginModel.fromJson(data))
          : apiFailure(data, fallbackMessage: 'Failed to update profile'),
      Failure(:final exception) => Failure(exception),
    };
  }

  @override
  Future<Result<Map<String, dynamic>>> deleteAccount() async {
    final result = await _dataSource.deleteAccount();
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(data)
          : apiFailure(data, fallbackMessage: 'Failed to delete account'),
      Failure(:final exception) => Failure(exception),
    };
  }

  @override
  Future<Result<Map<String, dynamic>>> uploadProfileImage({
    required Map<String, dynamic> postData,
  }) async {
    final result = await _dataSource.uploadProfileImage(postData);
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(data)
          : apiFailure(data, fallbackMessage: 'Failed to upload image'),
      Failure(:final exception) => Failure(exception),
    };
  }

  @override
  Future<Result<StaticModel>> getStaticPage({required String pageId}) async {
    final result = await _dataSource.getStaticPage(pageId);
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(StaticModel.fromJson(data))
          : apiFailure(data, fallbackMessage: 'Failed to load page'),
      Failure(:final exception) => Failure(exception),
    };
  }

  @override
  Future<Result<GeneralDataModel>> getGeneralSettings() async {
    final result = await _dataSource.getGeneralSettings();
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(GeneralDataModel.fromJson(data))
          : apiFailure(data, fallbackMessage: 'Failed to load settings'),
      Failure(:final exception) => Failure(exception),
    };
  }
}
