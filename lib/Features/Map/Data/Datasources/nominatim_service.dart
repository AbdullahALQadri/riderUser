import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

class NominatimService {
  final Dio _dio;

  NominatimService()
      : _dio = Dio(BaseOptions(
          baseUrl: 'https://nominatim.openstreetmap.org',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: const {
            'User-Agent': 'RidenApp/1.0 (contact: support@ridenapp.com)',
            'Accept-Language': 'ar',
          },
        ));

  Future<String> reverseGeocode(LatLng p) async {
    final res = await _dio.get(
      '/reverse',
      queryParameters: {
        'format': 'jsonv2',
        'lat': p.latitude,
        'lon': p.longitude,
        'zoom': 18,
        'addressdetails': 1,
      },
    );

    final data = res.data;
    final name = data?['display_name'];

    if (name == null || name.toString().trim().isEmpty) {
      return 'لم يتم العثور على عنوان';
    }

    return name.toString();
  }
}
