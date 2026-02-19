import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

enum MapStatus { initial, loading, ready, error }

class MapState extends Equatable {
  final MapStatus status;
  final LatLng center;
  final LatLng? selectedPoint;
  final String? selectedAddress;
  final String? errorMessage;

  const MapState({
    required this.status,
    required this.center,
    this.selectedPoint,
    this.selectedAddress,
    this.errorMessage,
  });

  factory MapState.initial() => const MapState(
        status: MapStatus.initial,
        center: LatLng(31.3099, 45.2803), // السماوة مبدئياً
      );

  MapState copyWith({
    MapStatus? status,
    LatLng? center,
    LatLng? selectedPoint,
    String? selectedAddress,
    String? errorMessage,
    bool clearSelected = false,
    bool clearError = false,
  }) {
    return MapState(
      status: status ?? this.status,
      center: center ?? this.center,
      selectedPoint: clearSelected ? null : (selectedPoint ?? this.selectedPoint),
      selectedAddress: clearSelected ? null : (selectedAddress ?? this.selectedAddress),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, center, selectedPoint, selectedAddress, errorMessage];
}
