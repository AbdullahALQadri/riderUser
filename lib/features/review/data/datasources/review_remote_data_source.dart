import 'package:ride_on/core/network/api_client.dart';
import 'package:ride_on/core/services/config.dart';
import 'package:ride_on/core/types/result.dart';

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
