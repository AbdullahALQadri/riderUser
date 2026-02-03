import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ride_on/Features/Booking/Domain/Repositories/i_booking_repository.dart';

class GetRideRequestStatusCubit extends Cubit<String> {
  final IBookingRepository _repository;
  StreamSubscription<String>? _subscription;

  GetRideRequestStatusCubit(this._repository) : super("");

  void listenToRouteStatus({required String rideId}) {
    _subscription?.cancel();
    _subscription = _repository.watchRideStatus(rideId).listen((status) {
      emit(status);
    });
  }

  void resetState() {
    _subscription?.cancel();
    emit("");
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

class GetRideRequestPaymentCubit extends Cubit<Map<String, String>> {
  final IBookingRepository _repository;
  StreamSubscription<Map<String, String>>? _subscription;

  GetRideRequestPaymentCubit(this._repository) : super({});

  void listenToPaymentStatusAndMethod({required String rideId}) {
    _subscription?.cancel();

    _subscription =
        _repository.watchPaymentStatus(rideId).listen((data) {
      emit(data);
    });
  }

  void resetStatus() {
    _subscription?.cancel();
    emit({});
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
