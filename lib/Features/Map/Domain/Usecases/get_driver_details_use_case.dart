import 'package:ride_on/Features/Map/Domain/Entities/driver_data.dart';
import 'package:ride_on/Features/Map/Domain/Repositories/i_map_repository.dart';

class GetDriverDetailsUseCase {
  final IMapRepository _repository;

  GetDriverDetailsUseCase(this._repository);

  Future<Driver?> call(String driverId) {
    return _repository.getDriverDetails(driverId);
  }
}
