import 'package:firebase_database/firebase_database.dart';
import 'package:ride_on/Features/Map/Domain/Datasources/i_map_firebase_data_source.dart';
import 'package:ride_on/Features/Map/Domain/Entities/driver_data.dart';

/// Encapsulates Firebase Realtime Database operations for the map feature.
class MapFirebaseDataSource implements IMapFirebaseDataSource {
  final FirebaseDatabase _realtimeDb;

  MapFirebaseDataSource({FirebaseDatabase? realtimeDb})
      : _realtimeDb = realtimeDb ?? FirebaseDatabase.instance;

  /// Streams real-time location updates for a specific driver.
  @override
  Stream<Driver?> watchDriverLocation(String driverId) {
    return _realtimeDb
        .ref('drivers/$driverId')
        .onValue
        .map((event) {
      final snapshot = event.snapshot;
      if (!snapshot.exists || snapshot.value == null) return null;
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      return Driver.fromMap(snapshot.key ?? driverId, data);
    });
  }

  /// Fetches a single snapshot of a driver's data.
  @override
  Future<Driver?> getDriverDetails(String driverId) async {
    final snapshot = await _realtimeDb.ref('drivers/$driverId').get();
    if (!snapshot.exists || snapshot.value == null) return null;
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return Driver.fromMap(snapshot.key ?? driverId, data);
  }

  /// Updates fields on a ride request in Realtime Database.
  @override
  Future<void> updateRideRequest({
    required String rideId,
    required Map<String, dynamic> data,
  }) async {
    await _realtimeDb.ref('ride_requests/$rideId').update(data);
  }

  /// Removes a ride request record from Realtime Database.
  @override
  Future<void> removeRideRequest(String rideId) async {
    await _realtimeDb.ref('ride_requests/$rideId').remove();
  }
}
