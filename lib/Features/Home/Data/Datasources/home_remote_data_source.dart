import 'package:riden_user_app/Core/Services/osm_geocoding_service.dart';
import 'package:riden_user_app/Core/Services/osrm_routing_service.dart';

/// Wraps OSM geocoding and OSRM routing calls for the home feature data layer.
class HomeRemoteDataSource {
  final OsmGeocodingService _geocoding;
  final OsrmRoutingService _routing;

  HomeRemoteDataSource({
    OsmGeocodingService? geocoding,
    OsrmRoutingService? routing,
  })  : _geocoding = geocoding ?? OsmGeocodingService(),
        _routing = routing ?? OsrmRoutingService();

  Future<Map<String, dynamic>> getRouteDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
    required String mode,
  }) async {
    return _routing.route(
      originLat: originLat,
      originLng: originLng,
      destLat: destLat,
      destLng: destLng,
    );
  }

  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) {
    return _geocoding.reverse(latitude: latitude, longitude: longitude);
  }

  Future<Map<String, double>?> forwardGeocode(String address) {
    return _geocoding.forward(address);
  }

  Future<List<Map<String, dynamic>>> searchAutocomplete(
    String query, {
    double? proximityLat,
    double? proximityLng,
  }) {
    return _geocoding.search(query);
  }

  Future<List<Map<String, double>>> getMatrix({
    required List<List<double>> origins,
    required List<List<double>> destinations,
  }) async {
    final results = await _routing.table(
      origins: origins,
      destinations: destinations,
    );
    return results;
  }
}
