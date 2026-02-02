import 'package:ride_on/features/map/domain/repositories/i_map_repository.dart';

class UpdateMapRideRequestParams {
  final String rideId;
  final Map<String, dynamic> data;

  const UpdateMapRideRequestParams({
    required this.rideId,
    required this.data,
  });
}

class UpdateMapRideRequestUseCase {
  final IMapRepository _repository;

  UpdateMapRideRequestUseCase(this._repository);

  Future<void> call(UpdateMapRideRequestParams params) {
    return _repository.updateRideRequest(
      rideId: params.rideId,
      data: params.data,
    );
  }
}
