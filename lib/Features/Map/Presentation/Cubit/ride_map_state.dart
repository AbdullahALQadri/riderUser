import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

enum RideMapStatus { initial, loading, ready, error }

/// Which location the user is currently setting on the map.
enum RideMapMode { pickup, destination }

class RideMapState extends Equatable {
  /// Real GPS location (blue dot).
  final LatLng? currentGpsLocation;

  /// User-selected pickup location.
  final LatLng? pickupLocation;

  /// Reverse-geocoded address for the pickup location.
  final String? pickupAddress;

  /// User-selected destination location.
  final LatLng? destinationLocation;

  /// Reverse-geocoded address for the destination location.
  final String? destinationAddress;

  /// OSRM route polyline points [[lat, lng], ...].
  final List<List<double>>? routePoints;

  /// Route distance in meters.
  final double? routeDistanceMeters;

  /// Route duration in seconds.
  final int? routeDurationSeconds;

  /// Whether the camera should follow the user's GPS.
  final bool followUserLocation;

  /// Whether the first GPS fix has been received.
  final bool hasFirstFix;

  /// GPS accuracy in meters (for accuracy circle).
  final double accuracy;

  /// Current interaction mode.
  final RideMapMode mode;

  /// Map status.
  final RideMapStatus status;

  /// Error message.
  final String? errorMessage;

  /// Whether route is currently being fetched.
  final bool isFetchingRoute;

  const RideMapState({
    this.currentGpsLocation,
    this.pickupLocation,
    this.pickupAddress,
    this.destinationLocation,
    this.destinationAddress,
    this.routePoints,
    this.routeDistanceMeters,
    this.routeDurationSeconds,
    this.followUserLocation = true,
    this.hasFirstFix = false,
    this.accuracy = 0,
    this.mode = RideMapMode.destination,
    this.status = RideMapStatus.initial,
    this.errorMessage,
    this.isFetchingRoute = false,
  });

  /// Default center: Al-Samawah, Iraq.
  static const LatLng defaultCenter = LatLng(31.3099, 45.2803);

  bool get hasRoute =>
      routePoints != null &&
      routePoints!.isNotEmpty &&
      destinationLocation != null;

  RideMapState copyWith({
    LatLng? currentGpsLocation,
    LatLng? pickupLocation,
    String? pickupAddress,
    LatLng? destinationLocation,
    String? destinationAddress,
    List<List<double>>? routePoints,
    double? routeDistanceMeters,
    int? routeDurationSeconds,
    bool? followUserLocation,
    bool? hasFirstFix,
    double? accuracy,
    RideMapMode? mode,
    RideMapStatus? status,
    String? errorMessage,
    bool? isFetchingRoute,
    bool clearDestination = false,
    bool clearRoute = false,
    bool clearDestinationAddress = false,
  }) {
    return RideMapState(
      currentGpsLocation: currentGpsLocation ?? this.currentGpsLocation,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      destinationLocation: clearDestination
          ? null
          : (destinationLocation ?? this.destinationLocation),
      destinationAddress: clearDestinationAddress
          ? null
          : (destinationAddress ?? this.destinationAddress),
      routePoints: clearRoute ? null : (routePoints ?? this.routePoints),
      routeDistanceMeters:
          clearRoute ? null : (routeDistanceMeters ?? this.routeDistanceMeters),
      routeDurationSeconds: clearRoute
          ? null
          : (routeDurationSeconds ?? this.routeDurationSeconds),
      followUserLocation: followUserLocation ?? this.followUserLocation,
      hasFirstFix: hasFirstFix ?? this.hasFirstFix,
      accuracy: accuracy ?? this.accuracy,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      errorMessage: errorMessage,
      isFetchingRoute: isFetchingRoute ?? this.isFetchingRoute,
    );
  }

  @override
  List<Object?> get props => [
        currentGpsLocation,
        pickupLocation,
        pickupAddress,
        destinationLocation,
        destinationAddress,
        routePoints,
        routeDistanceMeters,
        routeDurationSeconds,
        followUserLocation,
        hasFirstFix,
        accuracy,
        mode,
        status,
        errorMessage,
        isFetchingRoute,
      ];
}
