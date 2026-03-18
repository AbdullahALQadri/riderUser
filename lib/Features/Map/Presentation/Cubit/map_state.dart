import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

enum MapStatus { initial, loading, ready, error }

class MapState extends Equatable {
  /// Real GPS location (blue dot).
  final LatLng? currentGpsLocation;

  /// User-selected pickup location (red pin).
  final LatLng? pickupLocation;

  /// Reverse-geocoded address for the pickup location.
  final String? pickupAddress;

  /// Whether the camera should follow the user's GPS.
  final bool followUserLocation;

  /// Whether the first GPS fix has been received.
  final bool hasFirstFix;

  /// GPS accuracy in meters (for accuracy circle).
  final double accuracy;

  /// Map status.
  final MapStatus status;

  /// Error message.
  final String? errorMessage;

  const MapState({
    this.currentGpsLocation,
    this.pickupLocation,
    this.pickupAddress,
    this.followUserLocation = true,
    this.hasFirstFix = false,
    this.accuracy = 0,
    this.status = MapStatus.initial,
    this.errorMessage,
  });

  /// Default center: Al-Samawah, Iraq.
  static const LatLng defaultCenter = LatLng(31.3099, 45.2803);

  MapState copyWith({
    LatLng? currentGpsLocation,
    LatLng? pickupLocation,
    String? pickupAddress,
    bool? followUserLocation,
    bool? hasFirstFix,
    double? accuracy,
    MapStatus? status,
    String? errorMessage,
  }) {
    return MapState(
      currentGpsLocation: currentGpsLocation ?? this.currentGpsLocation,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      followUserLocation: followUserLocation ?? this.followUserLocation,
      hasFirstFix: hasFirstFix ?? this.hasFirstFix,
      accuracy: accuracy ?? this.accuracy,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        currentGpsLocation,
        pickupLocation,
        pickupAddress,
        followUserLocation,
        hasFirstFix,
        accuracy,
        status,
        errorMessage,
      ];
}
