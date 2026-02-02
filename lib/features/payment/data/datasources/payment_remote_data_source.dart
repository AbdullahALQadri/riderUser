import 'package:ride_on/core/network/api_client.dart';
import 'package:ride_on/core/services/config.dart';
import 'package:ride_on/core/types/result.dart';

class PaymentRemoteDataSource {
  final ApiClient _apiClient;

  PaymentRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> updatePaymentStatus({
    required String bookingId,
    required String paymentMethod,
  }) {
    return _apiClient.post(Config.updatePaymentStatusByUser, {
      'booking_id': bookingId,
      'payment_method': paymentMethod,
    });
  }

  Future<Result<Map<String, dynamic>>> applyCoupon(
      Map<String, dynamic> postData) {
    return _apiClient.post(Config.getItemPrices, postData);
  }
}
