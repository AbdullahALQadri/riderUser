import 'package:dio/dio.dart';

class OsmGeocodingService {
  final Dio _dio;

  OsmGeocodingService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://nominatim.openstreetmap.org',
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 12),
              headers: const {
                // مهم جدًا لـ Nominatim
                'User-Agent': 'RidenApp/1.0 (contact: support@ridenapp.com)',
                'Accept-Language': 'ar',
              },
            ));

  Future<String?> reverse({
    required double latitude,
    required double longitude,
  }) async {
    final res = await _dio.get(
      '/reverse',
      queryParameters: {
        'format': 'jsonv2',
        'lat': latitude,
        'lon': longitude,
        'zoom': 18,
        'addressdetails': 1,
      },
    );

    final data = res.data;
    final name = data?['display_name']?.toString();
    if (name == null || name.trim().isEmpty) return null;
    return name.trim();
  }

  /// Forward geocode: address -> {lat,lng}
  Future<Map<String, double>?> forward(String address) async {
    final res = await _dio.get(
      '/search',
      queryParameters: {
        'q': address,
        'format': 'jsonv2',
        'addressdetails': 1,
        'limit': 1,
      },
    );

    final data = res.data;
    if (data is List && data.isNotEmpty) {
      final first = data.first;
      final lat = double.tryParse(first['lat']?.toString() ?? '');
      final lon = double.tryParse(first['lon']?.toString() ?? '');
      if (lat != null && lon != null) {
        return {'lat': lat, 'lng': lon};
      }
    }
    return null;
  }

  /// Suggestions (autocomplete-like). Nominatim ليس autocomplete حقيقي لكنه يمشي كبداية.
  Future<List<Map<String, dynamic>>> search(String query) async {
    final res = await _dio.get(
      '/search',
      queryParameters: {
        'q': query,
        'format': 'jsonv2',
        'addressdetails': 1,
        'limit': 10,
      },
    );

    final data = res.data;
    if (data is! List) return [];

    return data.map<Map<String, dynamic>>((e) {
      final display = e['display_name']?.toString() ?? query;
      final lat = double.tryParse(e['lat']?.toString() ?? '') ?? 0.0;
      final lon = double.tryParse(e['lon']?.toString() ?? '') ?? 0.0;
      return {
        'description': display,
        'lat': lat,
        'lng': lon,
      };
    }).toList();
  }
}
