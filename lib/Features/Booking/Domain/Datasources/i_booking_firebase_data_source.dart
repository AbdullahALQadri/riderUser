/// Interface for booking feature Firebase data source.
///
/// Allows switching between real Firebase and mock implementations.
abstract class IBookingFirebaseDataSource {
  /// Reads the current status of a ride from Realtime Database.
  Future<Map<String, dynamic>?> getRideStatus(String rideId);

  /// Streams status changes for a specific ride.
  Stream<String> watchRideStatus(String rideId);

  /// Streams payment status/method changes for a ride.
  Stream<Map<String, String>> watchPaymentStatus(String rideId);

  /// Updates fields on a ride request in Realtime Database.
  Future<void> updateRideParameters({
    required String rideId,
    required Map<String, dynamic> parameters,
  });

  /// Removes a ride request record from Realtime Database.
  Future<void> removeRideRequest(String rideId);

  /// Creates or updates a ride request entry in Realtime Database.
  Future<void> createRideRequest({
    required String rideId,
    required Map<String, dynamic> rideData,
  });

  /// Sends a ride request to a driver via Firestore merge-set.
  Future<void> sendRideRequestToDriver({
    required String driverId,
    required Map<String, dynamic> rideData,
  });

  /// Watches for a driver's response on a ride request.
  Stream<String?> watchDriverResponse(String driverId);

  /// Clears the ride request field from a driver document.
  Future<void> clearDriverRideRequest(String driverId);

  /// Generates a unique ride ID.
  String generateRideId();

  /// Fetches driver details from Firestore by driver document ID.
  Future<Map<String, dynamic>?> getDriverDetails(String driverId);

  /// Updates arbitrary fields on a driver document.
  Future<void> updateDriverFields(String driverId, Map<String, dynamic> fields);

  /// Streams full driver document snapshots.
  Stream<Map<String, dynamic>?> watchDriverSnapshot(String driverId);

  /// Queries drivers whose ride_request.rideId matches the given rideId.
  Future<List<String>> queryDriversByRideId(String rideId);

  /// Reads the driver location from a ride request.
  Future<Map<String, double>?> getDriverLocation(String rideId);

  /// Reads a specific field from a ride request.
  Future<dynamic> getRideRequestField(String rideId, String field);

  /// Sets a complete ride request (used for initial creation).
  Future<void> setRideRequest({
    required String rideId,
    required Map<String, dynamic> rideData,
  });
}
