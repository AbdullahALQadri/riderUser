import 'package:ride_on/core/network/api_client.dart';
import 'package:ride_on/core/services/config.dart';
import 'package:ride_on/core/types/result.dart';

class HistoryRemoteDataSource {
  final ApiClient _apiClient;

  HistoryRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> getHistoryData(
      Map<String, dynamic> bookingKeyMap) {
    return _apiClient.post(Config.bookingRecord, bookingKeyMap);
  }
}
