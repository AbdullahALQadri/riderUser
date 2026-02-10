import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Review/Domain/Usecases/submit_review_use_case.dart';

abstract class ReviewState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ReviewInitial extends ReviewState {}

class ReviewLoading extends ReviewState {}

class ReviewSuceess extends ReviewState {
  @override
  List<Object?> get props => [];
}

class ReviewFailure extends ReviewState {
  final String? paymentMessage;
  ReviewFailure({this.paymentMessage});
  @override
  List<Object?> get props => [paymentMessage];
}

class ReviewCubit extends Cubit<ReviewState> {
  final SubmitReviewUseCase _submitReviewUseCase;

  ReviewCubit(this._submitReviewUseCase) : super(ReviewInitial());

  Future<void> submitReview({
    required String bookingId,
    required String rating,
    required String message,
  }) async {
    try {
      emit(ReviewLoading());
      final result = await _submitReviewUseCase(SubmitReviewParams(
        bookingId: bookingId,
        rating: rating,
        message: message,
      ));

      switch (result) {
        case Success():
          emit(ReviewSuceess());
        case Failure(:final exception):
          emit(ReviewFailure(paymentMessage: exception.message));
      }
    } catch (err) {
      emit(ReviewFailure(paymentMessage: '$err'));
    }
  }

  void resetState() {
    emit(ReviewInitial());
  }
}
