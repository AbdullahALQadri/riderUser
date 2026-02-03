import 'package:ride_on/Core/Types/result.dart';

abstract class IReviewRepository {
  Future<Result<Map<String, dynamic>>> submitReview({
    required String bookingId,
    required String rating,
    required String message,
  });
}
