import 'package:latlong2/latlong.dart';

class MapPickResult {
  final LatLng point;
  final String? address;

  const MapPickResult({
    required this.point,
    this.address,
  });
}
