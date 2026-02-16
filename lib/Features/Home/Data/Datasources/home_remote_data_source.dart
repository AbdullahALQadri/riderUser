import 'package:riden_user_app/Core/Services/mapbox_service.dart';

/// Wraps MapboxService calls for the home feature data layer.
class HomeRemoteDataSource {
  final MapboxService _mapsService;

  HomeRemoteDataSource({MapboxService? mapsService})
      : _mapsService = mapsService ?? MapboxService();

  Future<Map<String, dynamic>> getRouteDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
    required String mode,
  }) async {
    final result = await _mapsService.getDirections(
      sourceLat: originLat,
      sourceLng: originLng,
      destLat: destLat,
      destLng: destLng,
    );
    if (result == null) return {};
    return {
      'coordinates': result.coordinates,
      'distanceMeters': result.distanceMeters,
      'durationSeconds': result.durationSeconds,
    };
  }

  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) {
    return _mapsService.reverseGeocode(
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<Map<String, double>?> forwardGeocode(String address) {
    return _mapsService.forwardGeocode(address: address);
  }

  Future<List<Map<String, dynamic>>> searchAutocomplete(
    String query, {
    double? proximityLat,
    double? proximityLng,
  }) async {
    final suggestions = await _mapsService.searchAutocomplete(
      query: query,
      proximityLat: proximityLat,
      proximityLng: proximityLng,
    );
    return suggestions
        .map((s) => {
              'description': s.description,
              'lat': s.lat,
              'lng': s.lng,
            })
        .toList();
  }

  Future<List<Map<String, double>>> getMatrix({
    required List<List<double>> origins,
    required List<List<double>> destinations,
  }) async {
    final results = await _mapsService.getMatrix(
      origins: origins,
      destinations: destinations,
    );
    return results
        .map((r) => {
              'distanceMeters': r.distanceMeters,
              'durationSeconds': r.durationSeconds,
            })
        .toList();
  }
}
