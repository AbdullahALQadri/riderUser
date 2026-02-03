import 'package:ride_on/Core/Network/api_client.dart';
import 'package:ride_on/Config/Constants/app_config.dart';
import 'package:ride_on/Core/Types/result.dart';

class ReviewRemoteDataSource {
  final ApiClient _apiClient;

  ReviewRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> submitReview({
    required String bookingId,
    required String rating,
    required String message,
  }) {
    return _apiClient.post(Config.giveReviewByUser, {
      'booking_id': bookingId,
      'rating': rating,
      'message': message,
    });
  }
}
