import 'package:riden_user_app/Core/Network/i_api_client.dart';
import 'package:riden_user_app/Config/Constants/app_config.dart';
import 'package:riden_user_app/Core/Types/result.dart';

class ReviewRemoteDataSource {
  final IApiClient _apiClient;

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
