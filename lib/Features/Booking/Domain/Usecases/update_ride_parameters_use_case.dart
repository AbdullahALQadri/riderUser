import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';

class UpdateRideParametersParams {
  final String rideId;
  final Map<String, dynamic> parameters;
  const UpdateRideParametersParams({
    required this.rideId,
    required this.parameters,
  });
}

class UpdateRideParametersUseCase {
  final IBookingRepository _repository;

  UpdateRideParametersUseCase(this._repository);

  Future<void> call(UpdateRideParametersParams params) {
    return _repository.updateRideParameters(
      rideId: params.rideId,
      parameters: params.parameters,
    );
  }
}
