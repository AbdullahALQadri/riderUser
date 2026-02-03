import 'package:ride_on/Features/Map/Domain/Entities/driver_data.dart';
import 'package:ride_on/Features/Map/Domain/Repositories/i_map_repository.dart';

class WatchDriverLocationUseCase {
  final IMapRepository _repository;

  WatchDriverLocationUseCase(this._repository);

  Stream<Driver?> call(String driverId) {
    return _repository.watchDriverLocation(driverId);
  }
}
