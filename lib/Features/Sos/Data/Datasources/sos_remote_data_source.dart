import 'package:riden_user_app/Core/Network/i_api_client.dart';
import 'package:riden_user_app/Config/Constants/app_config.dart';
import 'package:riden_user_app/Core/Types/result.dart';

class SosRemoteDataSource {
  final IApiClient _apiClient;

  SosRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> getSosData() {
    return _apiClient.get(Config.sos, {});
  }
}
