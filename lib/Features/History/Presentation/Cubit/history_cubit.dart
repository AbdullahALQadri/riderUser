import 'package:riden_user_app/Features/History/Domain/Entities/history_data.dart';
import 'package:riden_user_app/Features/History/Domain/Usecases/get_history_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';

abstract class HistoryState extends Equatable {
  @override
  List<Object?> get props => [];
}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistorySuccess extends HistoryState {
  final HistoryModel? historyModel;
  final List<Bookings>? bookings;

  HistorySuccess({this.historyModel, this.bookings});

  @override
  List<Object?> get props => [historyModel, bookings];
}

class HistoryError extends HistoryState {
  final String? errorMessage;
  HistoryError({this.errorMessage});
  @override
  List<Object?> get props => [errorMessage];
}

class HistoryCubit extends Cubit<HistoryState> {
  final GetHistoryUseCase _getHistoryUseCase;

  HistoryCubit(this._getHistoryUseCase) : super(HistoryInitial());

  Future<void> getHistoryData({
    required Map<String, dynamic> bookingKeyMap,
  }) async {
    try {
      emit(HistoryLoading());
      final result = await _getHistoryUseCase(bookingKeyMap);

      switch (result) {
        case Success(:final data):
          emit(HistorySuccess(
            bookings: data.data?.bookings,
            historyModel: data,
          ));
        case Failure(:final exception):
          emit(HistoryError(errorMessage: exception.message));
      }
    } catch (error) {
      emit(HistoryError(errorMessage: '$error'));
    }
  }

  void resetHistoryData() {
    emit(HistoryInitial());
  }
}
