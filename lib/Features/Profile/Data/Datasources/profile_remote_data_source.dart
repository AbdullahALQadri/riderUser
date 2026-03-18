import 'package:riden_user_app/Core/Network/i_api_client.dart';
import 'package:riden_user_app/Config/Constants/app_config.dart';
import 'package:riden_user_app/Core/Types/result.dart';

class ProfileRemoteDataSource {
  final IApiClient _apiClient;

  ProfileRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> editProfile(
      Map<String, dynamic> postData) {
    return _apiClient.post(Config.editProfile, postData);
  }

  Future<Result<Map<String, dynamic>>> deleteAccount() {
    return _apiClient.post(Config.deleteAccount, {});
  }

  Future<Result<Map<String, dynamic>>> uploadProfileImage(
      Map<String, dynamic> postData) {
    return _apiClient.post(Config.uploadProfileImage, postData);
  }

  Future<Result<Map<String, dynamic>>> getStaticPage(String pageId) {
    return _apiClient.get(Config.staticPage, {'id': pageId});
  }

  Future<Result<Map<String, dynamic>>> getGeneralSettings() {
    return _apiClient.get(Config.getgeneralSettings, {});
  }
}
