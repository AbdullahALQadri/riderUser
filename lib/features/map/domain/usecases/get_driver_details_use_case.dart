import 'package:ride_on/features/map/domain/entities/driver_data.dart';
import 'package:ride_on/features/map/domain/repositories/i_map_repository.dart';

class GetDriverDetailsUseCase {
  final IMapRepository _repository;

  GetDriverDetailsUseCase(this._repository);

  Future<Driver?> call(String driverId) {
    return _repository.getDriverDetails(driverId);
  }
}
