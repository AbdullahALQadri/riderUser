import 'package:ride_on/features/map/data/datasources/map_firebase_data_source.dart';
import 'package:ride_on/features/map/domain/entities/driver_data.dart';
import 'package:ride_on/features/map/domain/repositories/i_map_repository.dart';

class MapRepository implements IMapRepository {
  final MapFirebaseDataSource _firebaseDataSource;

  MapRepository(this._firebaseDataSource);

  @override
  Stream<Driver?> watchDriverLocation(String driverId) {
    return _firebaseDataSource.watchDriverLocation(driverId);
  }

  @override
  Future<Driver?> getDriverDetails(String driverId) {
    return _firebaseDataSource.getDriverDetails(driverId);
  }

  @override
  Future<void> updateRideRequest({
    required String rideId,
    required Map<String, dynamic> data,
  }) {
    return _firebaseDataSource.updateRideRequest(rideId: rideId, data: data);
  }

  @override
  Future<void> removeRideRequest(String rideId) {
    return _firebaseDataSource.removeRideRequest(rideId);
  }
}
