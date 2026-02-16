import 'dart:convert';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;

class MapboxService {
  static const String _token = "PUT_YOUR_MAPBOX_TOKEN_HERE";

  // ===============================
  // Reverse Geocode (lat,lng -> address)
  // ===============================
  Future<String?> reverseGeocode(double lat, double lng) async {
    final url =
        "https://api.mapbox.com/geocoding/v5/mapbox.places/$lng,$lat.json"
        "?access_token=$_token&language=ar&limit=1";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) return null;

    final data = json.decode(res.body);
    final features = data["features"];
    if (features == null || features.isEmpty) return null;

    return _shortAddress(features[0]["place_name"]);
  }

  // ===============================
  // Autocomplete search
  // ===============================
  Future<List<MapboxSuggestion>> search(String query) async {
    if (query.isEmpty) return [];

    final url =
        "https://api.mapbox.com/geocoding/v5/mapbox.places/"
        "${Uri.encodeComponent(query)}.json"
        "?access_token=$_token&autocomplete=true&language=ar&limit=6";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) return [];

    final data = json.decode(res.body);
    final features = data["features"] as List;

    return features.map((e) {
      final center = e["center"];
      return MapboxSuggestion(
        name: _shortAddress(e["place_name"]),
        lat: center[1].toDouble(),
        lng: center[0].toDouble(),
      );
    }).toList();
  }

  // ===============================
  // Forward geocode (address -> lat,lng)
  // ===============================
  Future<Map<String, double>?> forward(String address) async {
    final url =
        "https://api.mapbox.com/geocoding/v5/mapbox.places/"
        "${Uri.encodeComponent(address)}.json"
        "?access_token=$_token&limit=1";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) return null;

    final data = json.decode(res.body);
    final features = data["features"];
    if (features == null || features.isEmpty) return null;

    final center = features[0]["center"];
    return {"lat": center[1].toDouble(), "lng": center[0].toDouble()};
  }

  // ===============================
  // Directions route polyline
  // ===============================
  Future<RouteResult?> getRoute(
      double oLat, double oLng, double dLat, double dLng) async {
    final url =
        "https://api.mapbox.com/directions/v5/mapbox/driving/"
        "$oLng,$oLat;$dLng,$dLat"
        "?geometries=geojson&access_token=$_token";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) return null;

    final data = json.decode(res.body);
    final route = data["routes"][0];

    return RouteResult(
      distanceMeters: route["distance"].toDouble(),
      durationSeconds: route["duration"].toDouble(),
      coordinates: List<List<double>>.from(
          route["geometry"]["coordinates"]
              .map((c) => [c[1].toDouble(), c[0].toDouble()])),
    );
  }

  String _shortAddress(String full) {
    final parts = full.split(',');
    if (parts.length <= 2) return full;
    return "${parts[0]}, ${parts[1]}";
  }
}

class MapboxSuggestion {
  final String name;
  final double lat;
  final double lng;

  MapboxSuggestion({required this.name, required this.lat, required this.lng});
}

class RouteResult {
  final double distanceMeters;
  final double durationSeconds;
  final List<List<double>> coordinates;

  RouteResult({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.coordinates,
  });
}
