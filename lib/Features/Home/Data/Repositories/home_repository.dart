import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';
import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

import 'package:riden_user_app/Core/Services/osm_geocoding_service.dart';
import 'package:riden_user_app/Core/Services/osrm_routing_service.dart';

class HomeRepositoryImpl implements IHomeRepository {
  final OsmGeocodingService _geocoding;
  final OsrmRoutingService _routing;

  // TODO: حقن خدمة الداتابيس/فايرستور للسائقين حسب مشروعك
  // final DriversDataSource _drivers;

  HomeRepositoryImpl({
    OsmGeocodingService? geocoding,
    OsrmRoutingService? routing,
  })  : _geocoding = geocoding ?? OsmGeocodingService(),
        _routing = routing ?? OsrmRoutingService();

  @override
  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) {
    return _geocoding.reverse(latitude: latitude, longitude: longitude);
  }

  @override
  Future<Map<String, double>?> forwardGeocode(String address) {
    return _geocoding.forward(address);
  }

  @override
  Future<List<Map<String, dynamic>>> searchAutocomplete(
    String query, {
    double? proximityLat,
    double? proximityLng,
  }) async {
    // Nominatim لا يدعم proximity بشكل ممتاز، فنتجاهله كبداية
    // لاحقًا إذا بدكم، ننتقل لـ Photon/Pelias مع bias
    return _geocoding.search(query);
  }

  @override
  Future<Map<String, dynamic>> getRouteDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
    required String mode,
  }) async {
    // OSRM profiles: driving / walking / cycling
    final profile = (mode.toLowerCase() == 'walking')
        ? 'walking'
        : (mode.toLowerCase() == 'cycling')
            ? 'cycling'
            : 'driving';

    return _routing.route(
      originLat: originLat,
      originLng: originLng,
      destLat: destLat,
      destLng: destLng,
      profile: profile,
    );
  }

  @override
  Future<List<Map<String, double>>> getMatrix({
    required List<List<double>> origins,
    required List<List<double>> destinations,
  }) {
    return _routing.table(origins: origins, destinations: destinations);
  }

  // هذا اتركيه كما هو من implementation الحالي عندك (Firestore)
  @override
  Future<List<Driver>> getNearbyDrivers({
    required double latitude,
    required double longitude,
    required double radiusKm,
    required String itemTypeId,
    String? rideId,
  }) {
    throw UnimplementedError(
      'Use your existing Firestore implementation here.',
    );
  }
}
