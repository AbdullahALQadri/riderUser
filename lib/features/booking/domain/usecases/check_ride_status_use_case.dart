import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/core/types/use_case.dart';
import 'package:ride_on/features/booking/domain/repositories/i_booking_repository.dart';

class CheckRideStatusParams {
  final String rideId;
  const CheckRideStatusParams(this.rideId);
}

class CheckRideStatusUseCase
    extends UseCase<Map<String, dynamic>, CheckRideStatusParams> {
  final IBookingRepository _repository;

  CheckRideStatusUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(CheckRideStatusParams params) {
    return _repository.checkRideStatus(params.rideId);
  }
}
