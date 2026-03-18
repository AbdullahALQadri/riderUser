import 'package:riden_user_app/Core/Types/result.dart';

/// Abstraction for booking-related data operations.
///
/// Covers both REST API calls (bookItem) and Firebase real-time operations
/// (ride requests, status monitoring).
abstract class IBookingRepository {
  /// Check ride request status from Realtime Database.
  Future<Result<Map<String, dynamic>>> checkRideStatus(String rideId);

  /// Listen to ride request status changes.
  Stream<String> watchRideStatus(String rideId);

  /// Listen to ride request payment status changes.
  Stream<Map<String, String>> watchPaymentStatus(String rideId);

  /// Update ride request parameters in Realtime Database.
  Future<void> updateRideParameters({
    required String rideId,
    required Map<String, dynamic> parameters,
  });

  /// Update payment info on a ride request.
  Future<void> updatePaymentInfo({
    required String rideId,
    required String paymentStatus,
    required String paymentMethod,
  });

  /// Remove a ride request record from Realtime Database.
  Future<void> removeRideRequest(String rideId);

  /// Send ride request to a specific driver via Firestore.
  Future<void> sendRideRequestToDriver({
    required String driverId,
    required Map<String, dynamic> rideData,
  });

  /// Listen for driver response on a ride request.
  Stream<String?> watchDriverResponse(String driverId);

  /// Clear ride request from driver in Firestore.
  Future<void> clearDriverRideRequest(String driverId);

  /// Create/update ride request entry in Realtime Database.
  Future<void> createRideRequestInDatabase({
    required String rideId,
    required Map<String, dynamic> rideData,
  });

  /// Set a complete ride request in RTDB (initial creation with .set).
  Future<void> setRideRequestInDatabase({
    required String rideId,
    required Map<String, dynamic> rideData,
  });

  /// Generate a unique ride ID.
  String generateRideId();

  /// Fetch driver details from Firestore.
  Future<Map<String, dynamic>?> getDriverDetails(String driverId);

  /// Update arbitrary fields on a driver document.
  Future<void> updateDriverFields(String driverId, Map<String, dynamic> fields);

  /// Stream full driver document snapshot.
  Stream<Map<String, dynamic>?> watchDriverSnapshot(String driverId);

  /// Query drivers whose ride_request.rideId matches.
  Future<List<String>> queryDriversByRideId(String rideId);

  /// Get driver location from a ride request in RTDB.
  Future<Map<String, double>?> getDriverLocation(String rideId);

  /// Read a specific field from a ride request.
  Future<dynamic> getRideRequestField(String rideId, String field);
}
