import 'package:riden_user_app/Features/Map/Domain/Datasources/i_map_firebase_data_source.dart';
import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';
import 'package:riden_user_app/Features/Map/Domain/Repositories/i_map_repository.dart';

class MapRepository implements IMapRepository {
  final IMapFirebaseDataSource _firebaseDataSource;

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
