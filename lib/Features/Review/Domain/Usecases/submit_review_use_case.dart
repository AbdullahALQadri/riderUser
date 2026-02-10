import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Review/Domain/Repositories/i_review_repository.dart';

class SubmitReviewUseCase
    extends UseCase<Map<String, dynamic>, SubmitReviewParams> {
  final IReviewRepository _repository;

  SubmitReviewUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(SubmitReviewParams params) {
    return _repository.submitReview(
      bookingId: params.bookingId,
      rating: params.rating,
      message: params.message,
    );
  }
}

class SubmitReviewParams extends Equatable {
  final String bookingId;
  final String rating;
  final String message;

  const SubmitReviewParams({
    required this.bookingId,
    required this.rating,
    required this.message,
  });

  @override
  List<Object?> get props => [bookingId, rating, message];
}
