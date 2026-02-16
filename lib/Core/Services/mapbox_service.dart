import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class MapboxService {
  static final MapboxService _instance = MapboxService._internal();
  factory MapboxService() => _instance;
  MapboxService._internal();

  static const _channel = MethodChannel('com.rideon/mapbox');
  String? _cachedToken;

  Future<String> getAccessToken() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken!;
    }
    try {
      _cachedToken = await _channel.invokeMethod<String>('getMapboxAccessToken');
    } catch (e) {
      _cachedToken = '';
    }
    return _cachedToken ?? '';
  }

  /// Reverse geocode: lat/lng -> detailed address string
  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final token = await getAccessToken();
      final url =
          'https://api.mapbox.com/search/geocode/v6/reverse'
          '?longitude=$longitude&latitude=$latitude'
          '&types=address,street,neighborhood,place'
          '&access_token=$token';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final features = data['features'] as List?;
        if (features != null && features.isNotEmpty) {
          final props = features[0]['properties'] as Map<String, dynamic>?;
          if (props == null) return null;

          // 1) full_address is the most complete
          final fullAddress = props['full_address'] as String?;
          if (fullAddress != null && fullAddress.isNotEmpty) {
            return fullAddress;
          }

          // 2) Build from name + place_formatted
          final name = props['name'] as String?;
          final placeFormatted = props['place_formatted'] as String?;
          if (name != null && name.isNotEmpty) {
            if (placeFormatted != null && placeFormatted.isNotEmpty) {
              return '$name, $placeFormatted';
            }
            return name;
          }

          // 3) Build from context fields
          final ctx = props['context'] as Map<String, dynamic>?;
          if (ctx != null) {
            final parts = <String>[];
            for (final key in ['street', 'neighborhood', 'place', 'region', 'country']) {
              final val = ctx[key];
              if (val is Map<String, dynamic>) {
                final n = val['name'] as String?;
                if (n != null && n.isNotEmpty) parts.add(n);
              }
            }
            if (parts.isNotEmpty) return parts.join(', ');
          }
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
      final token = await getAccessToken();
      final url =
          'https://api.mapbox.com/search/geocode/v6/forward'
          '?q=${Uri.encodeComponent(address)}'
          '&access_token=$token';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final features = data['features'] as List?;
        if (features != null && features.isNotEmpty) {
          final coords = features[0]['geometry']['coordinates'] as List;
          return {
            'lng': (coords[0] as num).toDouble(),
            'lat': (coords[1] as num).toDouble(),
          };
        }
      }
    } catch (e) {
      // silently fail
    }
    return null;
  }

  /// Search autocomplete: query -> list of suggestions
  Future<List<MapboxSuggestion>> searchAutocomplete({
    required String query,
    double? proximityLat,
    double? proximityLng,
  }) async {
    if (query.isEmpty) return [];
    try {
      final token = await getAccessToken();
      var url =
          'https://api.mapbox.com/search/geocode/v6/forward'
          '?q=${Uri.encodeComponent(query)}'
          '&autocomplete=true'
          '&limit=5'
          '&access_token=$token';

      // Bias results toward user's current location
      if (proximityLat != null && proximityLng != null) {
        url += '&proximity=$proximityLng,$proximityLat';
      }

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final features = data['features'] as List? ?? [];
        return features.map((f) {
          final props = f['properties'];
          final coords = f['geometry']['coordinates'] as List;
          return MapboxSuggestion(
            description: props['full_address'] ?? props['name'] ?? '',
            lat: (coords[1] as num).toDouble(),
            lng: (coords[0] as num).toDouble(),
          );
        }).toList();
      }
    } catch (e) {
      // silently fail
    }
    return [];
  }

  /// Get driving directions: returns list of [lng, lat] coordinates for polyline
  Future<DirectionsResult?> getDirections({
    required double sourceLat,
    required double sourceLng,
    required double destLat,
    required double destLng,
  }) async {
    try {
      final token = await getAccessToken();
      final url =
          'https://api.mapbox.com/directions/v5/mapbox/driving'
          '/$sourceLng,$sourceLat;$destLng,$destLat'
          '?geometries=geojson&overview=full'
          '&access_token=$token';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final routes = data['routes'] as List?;
        if (routes != null && routes.isNotEmpty) {
          final route = routes[0];
          final geometry = route['geometry'];
          final coordinates = (geometry['coordinates'] as List)
              .map((c) => [
                    (c[1] as num).toDouble(), // lat
                    (c[0] as num).toDouble(), // lng
                  ])
              .toList();
          final distance = (route['distance'] as num).toDouble();
          final duration = (route['duration'] as num).toDouble();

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
      final token = await getAccessToken();

      // Mapbox Matrix API format: lng,lat;lng,lat;...
      // Sources are listed first, then destinations
      final allCoords = <String>[];
      for (final o in origins) {
        allCoords.add('${o[1]},${o[0]}'); // lng,lat
      }
      for (final d in destinations) {
        allCoords.add('${d[1]},${d[0]}'); // lng,lat
      }
      final coordsStr = allCoords.join(';');

      final sourceIndices =
          List.generate(origins.length, (i) => i).join(';');
      final destIndices = List.generate(
              destinations.length, (i) => i + origins.length)
          .join(';');

      final url =
          'https://api.mapbox.com/directions-matrix/v1/mapbox/driving'
          '/$coordsStr'
          '?sources=$sourceIndices'
          '&destinations=$destIndices'
          '&annotations=distance,duration'
          '&access_token=$token';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final distances = data['distances'] as List?;
        final durations = data['durations'] as List?;
        if (distances != null && durations != null) {
          final results = <MatrixResult>[];
          for (int i = 0; i < distances.length; i++) {
            final distRow = distances[i] as List;
            final durRow = durations[i] as List;
            for (int j = 0; j < distRow.length; j++) {
              results.add(MatrixResult(
                originIndex: i,
                destinationIndex: j,
                distanceMeters: (distRow[j] as num?)?.toDouble() ?? -1,
                durationSeconds: (durRow[j] as num?)?.toDouble() ?? -1,
              ));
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
}

class MapboxSuggestion {
  final String description;
  final double lat;
  final double lng;

  MapboxSuggestion({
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
