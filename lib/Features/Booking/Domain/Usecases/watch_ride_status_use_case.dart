import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';

class WatchRideStatusUseCase {
  final IBookingRepository _repository;

  WatchRideStatusUseCase(this._repository);

  Stream<String> call(String rideId) {
    return _repository.watchRideStatus(rideId);
  }
}

class WatchPaymentStatusUseCase {
  final IBookingRepository _repository;

  WatchPaymentStatusUseCase(this._repository);

  Stream<Map<String, String>> call(String rideId) {
    return _repository.watchPaymentStatus(rideId);
  }
}
