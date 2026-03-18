import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';

class SendRideRequestParams {
  final String driverId;
  final Map<String, dynamic> rideData;
  const SendRideRequestParams({
    required this.driverId,
    required this.rideData,
  });
}

class SendRideRequestUseCase {
  final IBookingRepository _repository;

  SendRideRequestUseCase(this._repository);

  Future<void> call(SendRideRequestParams params) {
    return _repository.sendRideRequestToDriver(
      driverId: params.driverId,
      rideData: params.rideData,
    );
  }
}
