import 'package:riden_user_app/Core/Network/api_response_mixin.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Review/Data/Datasources/review_remote_data_source.dart';
import 'package:riden_user_app/Features/Review/Domain/Repositories/i_review_repository.dart';

class ReviewRepository with ApiResponseMixin implements IReviewRepository {
  final ReviewRemoteDataSource _dataSource;

  ReviewRepository(this._dataSource);

  @override
  Future<Result<Map<String, dynamic>>> submitReview({
    required String bookingId,
    required String rating,
    required String message,
  }) async {
    final result = await _dataSource.submitReview(
      bookingId: bookingId,
      rating: rating,
      message: message,
    );
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(data)
          : apiFailure(data, fallbackMessage: 'Failed to submit review'),
      Failure(:final exception) => Failure(exception),
    };
  }
}
