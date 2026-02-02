import 'package:ride_on/core/network/api_client.dart';
import 'package:ride_on/core/services/config.dart';
import 'package:ride_on/core/types/result.dart';

class VehicleRemoteDataSource {
  final ApiClient _apiClient;

  VehicleRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> getCategories() {
    return _apiClient.get(Config.getAllCategories, {});
  }

  Future<Result<Map<String, dynamic>>> getItemPrice(
      Map<String, dynamic> data) {
    return _apiClient.post(Config.getItemPrices, data);
  }

  Future<Result<Map<String, dynamic>>> bookRide(
      Map<String, dynamic> data) {
    return _apiClient.post(Config.bookItem, data);
  }

  Future<Result<Map<String, dynamic>>> updateRideStatus({
    required String bookingId,
    required String rideStatus,
  }) {
    return _apiClient.post(Config.updateBookingStatusByUser, {
      'booking_id': bookingId,
      'status': rideStatus,
    });
  }
}
