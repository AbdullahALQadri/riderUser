import 'package:ride_on/Core/Services/mapbox_service.dart';

/// Wraps MapboxService calls for the home feature data layer.
class HomeRemoteDataSource {
  final MapboxService _mapboxService;

  HomeRemoteDataSource({MapboxService? mapboxService})
      : _mapboxService = mapboxService ?? MapboxService();

  Future<Map<String, dynamic>> getRouteDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
    required String mode,
  }) async {
    final result = await _mapboxService.getDirections(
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
    return _mapboxService.reverseGeocode(
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<Map<String, double>?> forwardGeocode(String address) {
    return _mapboxService.forwardGeocode(address: address);
  }

  Future<List<Map<String, dynamic>>> searchAutocomplete(String query) async {
    final suggestions =
        await _mapboxService.searchAutocomplete(query: query);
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
    final results = await _mapboxService.getMatrix(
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
