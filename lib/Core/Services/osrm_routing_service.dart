import 'package:dio/dio.dart';

class OsrmRoutingService {
  final Dio _dio;

  OsrmRoutingService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://router.project-osrm.org',
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 12),
            ));

  /// Returns: {coordinates: List<List<double>> (lat,lng), distanceMeters, durationSeconds}
  Future<Map<String, dynamic>> route({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
    String profile = 'driving',
  }) async {
    // OSRM uses lon,lat order
    final path =
        '/route/v1/$profile/$originLng,$originLat;$destLng,$destLat';

    final res = await _dio.get(
      path,
      queryParameters: {
        'overview': 'full',
        'geometries': 'geojson',
        'steps': false,
      },
    );

    final data = res.data;
    final routes = data?['routes'];
    if (routes is! List || routes.isEmpty) return {};

    final r0 = routes[0];
    final dist = (r0['distance'] as num?)?.toDouble();
    final dur = (r0['duration'] as num?)?.toDouble();

    // geojson coordinates are [lon, lat]
    final coords = r0['geometry']?['coordinates'];
    if (coords is! List) return {};

    final latlng = coords.map<List<double>>((c) {
      final lon = (c[0] as num).toDouble();
      final lat = (c[1] as num).toDouble();
      return [lat, lon];
    }).toList();

    return {
      'coordinates': latlng,
      'distanceMeters': dist ?? 0.0,
      'durationSeconds': (dur ?? 0.0).round(),
    };
  }

  /// Matrix: returns list with each origin-destination pair
  Future<List<Map<String, double>>> table({
    required List<List<double>> origins,
    required List<List<double>> destinations,
    String profile = 'driving',
  }) async {
    // origins/destinations format: [ [lat,lng], ... ]
    final all = <List<double>>[...origins, ...destinations];

    final coords = all
        .map((p) => '${p[1]},${p[0]}') // lon,lat
        .join(';');

    final sources = List.generate(origins.length, (i) => i).join(';');
    final destIdxStart = origins.length;
    final destinationsIdx =
        List.generate(destinations.length, (i) => destIdxStart + i).join(';');

    final path = '/table/v1/$profile/$coords';

    final res = await _dio.get(
      path,
      queryParameters: {
        'sources': sources,
        'destinations': destinationsIdx,
        'annotations': 'distance,duration',
      },
    );

    final data = res.data;
    final distances = data?['distances'];
    final durations = data?['durations'];

    if (distances is! List || durations is! List) return [];

    final out = <Map<String, double>>[];
    for (var i = 0; i < origins.length; i++) {
      for (var j = 0; j < destinations.length; j++) {
        final d = (distances[i][j] as num?)?.toDouble() ?? 0.0;
        final t = (durations[i][j] as num?)?.toDouble() ?? 0.0;
        out.add({'distanceMeters': d, 'durationSeconds': t});
      }
    }
    return out;
  }
}
