import 'package:ride_on/core/network/api_response_mixin.dart';
import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/features/auth/domain/entities/login_data.dart';
import 'package:ride_on/features/home/domain/entities/general_data.dart';
import 'package:ride_on/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:ride_on/features/profile/domain/repositories/i_profile_repository.dart';
import 'package:ride_on/features/profile/domain/entities/static_data.dart';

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
