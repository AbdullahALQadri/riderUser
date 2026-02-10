import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';

class CheckRideStatusState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CheckRideInitial extends CheckRideStatusState {}

class CheckRideLoading extends CheckRideStatusState {}

class CheckRideSuccess extends CheckRideStatusState {
  final String status, paymentStatus;

  CheckRideSuccess(this.status, this.paymentStatus);
}

class CheckRideSuccessDriver extends CheckRideStatusState {
  final String status, paymentStatus, bookingId;

  CheckRideSuccessDriver(this.status, this.paymentStatus, this.bookingId);
}

class CheckRideFailed extends CheckRideStatusState {
  final String error;

  CheckRideFailed(this.error);
}

class CheckRideFailedDriver extends CheckRideStatusState {
  final String error;

  CheckRideFailedDriver(this.error);
}

class CheckStatusCubit extends Cubit<CheckRideStatusState> {
  final IBookingRepository _repository;

  CheckStatusCubit(this._repository) : super(CheckRideInitial());

  Future<void> checkStatus(String rideId) async {
    try {
      emit(CheckRideLoading());

      final result = await _repository.checkRideStatus(rideId);

      switch (result) {
        case Success(:final data):
          final String status = data["status"]?.toString() ?? "";
          final String paymentStatus = data["paymentStatus"]?.toString() ?? "";
          emit(CheckRideSuccess(status, paymentStatus));
        case Failure(:final exception):
          emit(CheckRideFailed(exception.message));
      }
    } catch (e) {
      emit(CheckRideFailed("Error fetching ride data."));
    }
  }
}
