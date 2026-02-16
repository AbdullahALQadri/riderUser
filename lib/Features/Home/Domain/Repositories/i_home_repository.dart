import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

/// Abstraction for home-related data operations.
///
/// Covers Firestore geospatial queries for nearby drivers and
/// Google Maps API calls for geocoding/routing.
abstract class IHomeRepository {
  /// Find nearby available drivers within a radius of the given location.
  Future<List<Driver>> getNearbyDrivers({
    required double latitude,
    required double longitude,
    required double radiusKm,
    required String itemTypeId,
    String? rideId,
  });

  /// Get route directions between two points via Google Maps.
  Future<Map<String, dynamic>> getRouteDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
    required String mode,
  });

  /// Reverse geocode a lat/lng into an address string.
  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  });

  /// Forward geocode an address into coordinates.
  Future<Map<String, double>?> forwardGeocode(String address);

  /// Get address suggestions for autocomplete.
  Future<List<Map<String, dynamic>>> searchAutocomplete(
    String query, {
    double? proximityLat,
    double? proximityLng,
  });

  /// Get distance matrix between origins and destinations via Google Maps.
  Future<List<Map<String, double>>> getMatrix({
    required List<List<double>> origins,
    required List<List<double>> destinations,
  });
}
