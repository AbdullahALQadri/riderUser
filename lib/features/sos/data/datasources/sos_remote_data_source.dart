import 'package:ride_on/core/network/api_client.dart';
import 'package:ride_on/core/services/config.dart';
import 'package:ride_on/core/types/result.dart';

class SosRemoteDataSource {
  final ApiClient _apiClient;

  SosRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> getSosData() {
    return _apiClient.get(Config.sos, {});
  }
}
