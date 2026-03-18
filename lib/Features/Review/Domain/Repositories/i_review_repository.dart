import 'package:riden_user_app/Core/Types/result.dart';

abstract class IReviewRepository {
  Future<Result<Map<String, dynamic>>> submitReview({
    required String bookingId,
    required String rating,
    required String message,
  });
}
