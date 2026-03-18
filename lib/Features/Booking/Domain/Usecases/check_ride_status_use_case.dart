import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';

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
