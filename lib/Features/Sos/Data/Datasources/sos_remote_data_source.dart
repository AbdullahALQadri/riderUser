import 'package:ride_on/Core/Network/i_api_client.dart';
import 'package:ride_on/Config/Constants/app_config.dart';
import 'package:ride_on/Core/Types/result.dart';

class SosRemoteDataSource {
  final IApiClient _apiClient;

  SosRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> getSosData() {
    return _apiClient.get(Config.sos, {});
  }
}
