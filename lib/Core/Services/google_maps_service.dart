import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class GoogleMapsService {
  static final GoogleMapsService _instance = GoogleMapsService._internal();
  factory GoogleMapsService() => _instance;
  GoogleMapsService._internal();

  static const _channel = MethodChannel('com.rideon/maps');
  String? _cachedKey;

  Future<String> getApiKey() async {
    if (_cachedKey != null && _cachedKey!.isNotEmpty) {
      return _cachedKey!;
    }
    try {
      _cachedKey = await _channel.invokeMethod<String>('getGoogleMapsApiKey');
    } catch (e) {
      _cachedKey = '';
    }
    return _cachedKey ?? '';
  }

  /// Reverse geocode: lat/lng -> address string
  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final key = await getApiKey();
      final url =
          'https://maps.googleapis.com/maps/api/geocode/json'
          '?latlng=$latitude,$longitude'
          '&key=$key';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results[0]['formatted_address'];
        }
      }
    } catch (e) {
      // silently fail
    }
    return null;
  }

  /// Forward geocode: address -> {lat, lng}
  Future<Map<String, double>?> forwardGeocode({
    required String address,
  }) async {
    try {
      final key = await getApiKey();
      final url =
          'https://maps.googleapis.com/maps/api/geocode/json'
          '?address=${Uri.encodeComponent(address)}'
          '&key=$key';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          final location = results[0]['geometry']['location'];
          return {
            'lat': (location['lat'] as num).toDouble(),
            'lng': (location['lng'] as num).toDouble(),
          };
        }
      }
    } catch (e) {
      // silently fail
    }
    return null;
  }

  /// Search autocomplete: query -> list of suggestions
  Future<List<GoogleMapsSuggestion>> searchAutocomplete({
    required String query,
  }) async {
    if (query.isEmpty) return [];
    try {
      final key = await getApiKey();
      final url =
          'https://maps.googleapis.com/maps/api/geocode/json'
          '?address=${Uri.encodeComponent(query)}'
          '&key=$key';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List? ?? [];
        return results.take(5).map((r) {
          final location = r['geometry']['location'];
          return GoogleMapsSuggestion(
            description: r['formatted_address'] ?? '',
            lat: (location['lat'] as num).toDouble(),
            lng: (location['lng'] as num).toDouble(),
          );
        }).toList();
      }
    } catch (e) {
      // silently fail
    }
    return [];
  }

  /// Get driving directions: returns list of [lat, lng] coordinates for polyline
  Future<DirectionsResult?> getDirections({
    required double sourceLat,
    required double sourceLng,
    required double destLat,
    required double destLng,
  }) async {
    try {
      final key = await getApiKey();
      final url =
          'https://maps.googleapis.com/maps/api/directions/json'
          '?origin=$sourceLat,$sourceLng'
          '&destination=$destLat,$destLng'
          '&key=$key';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final routes = data['routes'] as List?;
        if (routes != null && routes.isNotEmpty) {
          final route = routes[0];
          final legs = route['legs'] as List;
          final leg = legs[0];

          final distance = (leg['distance']['value'] as num).toDouble();
          final duration = (leg['duration']['value'] as num).toDouble();

          // Decode the overview polyline
          final encodedPolyline =
              route['overview_polyline']['points'] as String;
          final coordinates = _decodePolyline(encodedPolyline);

          return DirectionsResult(
            coordinates: coordinates,
            distanceMeters: distance,
            durationSeconds: duration,
          );
        }
      }
    } catch (e) {
      // silently fail
    }
    return null;
  }

  /// Distance matrix: returns list of {distance, duration} for each origin->destination pair
  Future<List<MatrixResult>> getMatrix({
    required List<List<double>> origins, // [[lat, lng], ...]
    required List<List<double>> destinations, // [[lat, lng], ...]
  }) async {
    try {
      final key = await getApiKey();

      final originsStr = origins.map((o) => '${o[0]},${o[1]}').join('|');
      final destsStr =
          destinations.map((d) => '${d[0]},${d[1]}').join('|');

      final url =
          'https://maps.googleapis.com/maps/api/distancematrix/json'
          '?origins=$originsStr'
          '&destinations=$destsStr'
          '&key=$key';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rows = data['rows'] as List?;
        if (rows != null) {
          final results = <MatrixResult>[];
          for (int i = 0; i < rows.length; i++) {
            final elements = rows[i]['elements'] as List;
            for (int j = 0; j < elements.length; j++) {
              final element = elements[j];
              if (element['status'] == 'OK') {
                results.add(MatrixResult(
                  originIndex: i,
                  destinationIndex: j,
                  distanceMeters:
                      (element['distance']['value'] as num).toDouble(),
                  durationSeconds:
                      (element['duration']['value'] as num).toDouble(),
                ));
              } else {
                results.add(MatrixResult(
                  originIndex: i,
                  destinationIndex: j,
                  distanceMeters: -1,
                  durationSeconds: -1,
                ));
              }
            }
          }
          return results;
        }
      }
    } catch (e) {
      // silently fail
    }
    return [];
  }

  /// Decode Google's encoded polyline format into [[lat, lng], ...]
  List<List<double>> _decodePolyline(String encoded) {
    List<List<double>> points = [];
    int index = 0;
    int lat = 0;
    int lng = 0;

    while (index < encoded.length) {
      int shift = 0;
      int result = 0;
      int b;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add([lat / 1E5, lng / 1E5]);
    }
    return points;
  }
}

class GoogleMapsSuggestion {
  final String description;
  final double lat;
  final double lng;

  GoogleMapsSuggestion({
    required this.description,
    required this.lat,
    required this.lng,
  });
}

class DirectionsResult {
  final List<List<double>> coordinates; // [[lat, lng], ...]
  final double distanceMeters;
  final double durationSeconds;

  DirectionsResult({
    required this.coordinates,
    required this.distanceMeters,
    required this.durationSeconds,
  });
}

class MatrixResult {
  final int originIndex;
  final int destinationIndex;
  final double distanceMeters;
  final double durationSeconds;

  MatrixResult({
    required this.originIndex,
    required this.destinationIndex,
    required this.distanceMeters,
    required this.durationSeconds,
  });
}
