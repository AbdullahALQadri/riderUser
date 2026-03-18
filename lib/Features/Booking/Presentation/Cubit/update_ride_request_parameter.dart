import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';

class UpdateRideRequestParameterCubit extends Cubit<String> {
  final IBookingRepository _repository;

  UpdateRideRequestParameterCubit(this._repository) : super("");

  void updatePaymentStatus({
    required String rideId,
    required String paymentStatus,
  }) async {
    try {
      await _repository.updateRideParameters(
        rideId: rideId,
        parameters: {'paymentStatus': paymentStatus},
      );
      await _repository.removeRideRequest(rideId);
    } catch (_) {}
  }

  void updatePaymentMehod({
    required String rideId,
    required String paymentMethod,
  }) async {
    try {
      await _repository.updateRideParameters(
        rideId: rideId,
        parameters: {'paymentMethod': paymentMethod},
      );
    } catch (_) {}
  }

  void updatePaymentAmountFirebase({
    required String rideId,
    required String totalFare,
    required String couponApply,
    required String discountFare,
  }) async {
    try {
      await _repository.updateRideParameters(
        rideId: rideId,
        parameters: {
          'travelCharges': totalFare,
          'couponApply': couponApply,
          'discountFare': discountFare,
        },
      );
    } catch (_) {}
  }

  Future<void> updateFirebaseUserParameter({
    required Map<String, dynamic> userParameter,
    required String rideId,
  }) async {
    try {
      if (rideId.isNotEmpty) {
        await _repository.updateRideParameters(
          rideId: rideId,
          parameters: userParameter,
        );
      }
    } catch (_) {}
  }

  void resetState() {
    emit("");
  }
}
