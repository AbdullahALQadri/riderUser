import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

/// Interface for home feature Firebase data source.
///
/// Allows switching between real Firebase and mock implementations.
abstract class IHomeFirebaseDataSource {
  /// Queries nearby available drivers.
  Future<List<Driver>> getNearbyDrivers({
    required double latitude,
    required double longitude,
    required double radiusKm,
    required String itemTypeId,
    String? rideId,
  });
}
