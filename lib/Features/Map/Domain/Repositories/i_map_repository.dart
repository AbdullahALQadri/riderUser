import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

/// Abstraction for map-related data operations.
///
/// Covers Firebase Realtime Database streaming for driver location
/// and ride request management on the map screen.
abstract class IMapRepository {
  /// Stream real-time location updates for a driver.
  Stream<Driver?> watchDriverLocation(String driverId);

  /// Get a single snapshot of a driver's current data.
  Future<Driver?> getDriverDetails(String driverId);

  /// Update ride request fields in Realtime Database.
  Future<void> updateRideRequest({
    required String rideId,
    required Map<String, dynamic> data,
  });

  /// Remove a ride request from Realtime Database.
  Future<void> removeRideRequest(String rideId);
}
