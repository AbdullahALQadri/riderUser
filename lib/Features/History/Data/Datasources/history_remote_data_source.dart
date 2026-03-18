import 'package:riden_user_app/Core/Network/i_api_client.dart';
import 'package:riden_user_app/Config/Constants/app_config.dart';
import 'package:riden_user_app/Core/Types/result.dart';

class HistoryRemoteDataSource {
  final IApiClient _apiClient;

  HistoryRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> getHistoryData(
      Map<String, dynamic> bookingKeyMap) {
    return _apiClient.post(Config.bookingRecord, bookingKeyMap);
  }
}
