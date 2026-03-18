import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';
import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

class GetNearbyDriversParams {
  final double latitude;
  final double longitude;
  final double radiusKm;
  final String itemTypeId;
  final String? rideId;

  const GetNearbyDriversParams({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    required this.itemTypeId,
    this.rideId,
  });
}

class GetNearbyDriversUseCase {
  final IHomeRepository _repository;

  GetNearbyDriversUseCase(this._repository);

  Future<List<Driver>> call(GetNearbyDriversParams params) {
    return _repository.getNearbyDrivers(
      latitude: params.latitude,
      longitude: params.longitude,
      radiusKm: params.radiusKm,
      itemTypeId: params.itemTypeId,
      rideId: params.rideId,
    );
  }
}
