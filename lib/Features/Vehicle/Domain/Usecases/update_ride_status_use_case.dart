import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Repositories/i_vehicle_repository.dart';

class UpdateRideStatusUseCase
    extends UseCase<Map<String, dynamic>, UpdateRideStatusParams> {
  final IVehicleRepository _repository;

  UpdateRideStatusUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(UpdateRideStatusParams params) {
    return _repository.updateRideStatus(
      bookingId: params.bookingId,
      rideStatus: params.rideStatus,
    );
  }
}

class UpdateRideStatusParams extends Equatable {
  final String bookingId;
  final String rideStatus;

  const UpdateRideStatusParams({
    required this.bookingId,
    required this.rideStatus,
  });

  @override
  List<Object?> get props => [bookingId, rideStatus];
}
