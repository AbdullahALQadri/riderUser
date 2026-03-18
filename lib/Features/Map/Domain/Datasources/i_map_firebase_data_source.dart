import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

/// Interface for map feature Firebase data source.
///
/// Allows switching between real Firebase and mock implementations.
abstract class IMapFirebaseDataSource {
  /// Streams real-time location updates for a specific driver.
  Stream<Driver?> watchDriverLocation(String driverId);

  /// Fetches a single snapshot of a driver's data.
  Future<Driver?> getDriverDetails(String driverId);

  /// Updates fields on a ride request in Realtime Database.
  Future<void> updateRideRequest({
    required String rideId,
    required Map<String, dynamic> data,
  });

  /// Removes a ride request record from Realtime Database.
  Future<void> removeRideRequest(String rideId);
}
