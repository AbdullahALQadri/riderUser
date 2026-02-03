import 'package:ride_on/Core/Network/api_client.dart';
import 'package:ride_on/Config/Constants/app_config.dart';
import 'package:ride_on/Core/Types/result.dart';

class HistoryRemoteDataSource {
  final ApiClient _apiClient;

  HistoryRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> getHistoryData(
      Map<String, dynamic> bookingKeyMap) {
    return _apiClient.post(Config.bookingRecord, bookingKeyMap);
  }
}
