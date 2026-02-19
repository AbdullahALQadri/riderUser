import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:riden_user_app/Core/Services/location_manager.dart';
import 'package:riden_user_app/Core/Services/location_service.dart';
import 'package:riden_user_app/Features/Map/Data/Datasources/nominatim_service.dart';

import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  final NominatimService _nominatim;
  final LocationManager _locationManager;

  StreamSubscription<LocationState>? _locationSubscription;

  MapCubit({NominatimService? nominatim, LocationManager? locationManager})
      : _nominatim = nominatim ?? NominatimService(),
        _locationManager = locationManager ?? LocationManager(),
        super(const MapState());

  /// Initialize: start location stream and wait for first fix.
  Future<void> init(BuildContext context) async {
    emit(state.copyWith(status: MapStatus.loading));

    final available =
        await LocationService().ensureLocationAvailable(context);
    if (!available) {
      emit(state.copyWith(
        status: MapStatus.error,
        errorMessage: 'Location not available',
      ));
      return;
    }

    await _locationManager.start();

    _locationSubscription?.cancel();
    _locationSubscription = _locationManager.stateStream.listen((locState) {
      if (locState.error != null) {
        emit(state.copyWith(
          status: MapStatus.error,
          errorMessage: locState.error.toString(),
        ));
        return;
      }

      if (locState.position != null) {
        final gpsLatLng = LatLng(
          locState.position!.latitude,
          locState.position!.longitude,
        );

        final isFirstFix = !state.hasFirstFix && locState.hasFirstFix;

        emit(state.copyWith(
          currentGpsLocation: gpsLatLng,
          accuracy: locState.position!.accuracy,
          hasFirstFix: state.hasFirstFix || locState.hasFirstFix,
          status: MapStatus.ready,
          // On first fix: set pickup = gps location
          pickupLocation: isFirstFix ? gpsLatLng : state.pickupLocation,
          // Stop following after user moves map
          followUserLocation:
              isFirstFix ? true : state.followUserLocation,
        ));

        // Reverse geocode on first fix
        if (isFirstFix) {
          _reverseGeocodePickup(gpsLatLng);
        }
      }
    });
  }

  /// Called when the user drags the map. The red pin stays centered,
  /// so the pickup location updates to the new map center.
  Future<void> onMapMoved(LatLng newCenter) async {
    emit(state.copyWith(
      pickupLocation: newCenter,
      followUserLocation: false,
      pickupAddress: null,
    ));
  }

  /// Called when the user stops dragging (map idle).
  /// Reverse geocode the new pickup position.
  Future<void> onMapIdle(LatLng center) async {
    await _reverseGeocodePickup(center);
  }

  /// Called when user taps the map.
  Future<void> selectPoint(LatLng point) async {
    emit(state.copyWith(
      pickupLocation: point,
      followUserLocation: false,
      pickupAddress: null,
    ));
    await _reverseGeocodePickup(point);
  }

  /// Locate-me button: recenter on current GPS.
  Future<void> locateMe() async {
    final pos = await _locationManager.getCurrentPosition();
    if (pos != null) {
      final gpsLatLng = LatLng(pos.latitude, pos.longitude);
      emit(state.copyWith(
        currentGpsLocation: gpsLatLng,
        pickupLocation: gpsLatLng,
        followUserLocation: true,
        accuracy: pos.accuracy,
      ));
      await _reverseGeocodePickup(gpsLatLng);
    }
  }

  Future<void> _reverseGeocodePickup(LatLng point) async {
    try {
      final address = await _nominatim.reverseGeocode(point);
      if (!isClosed) {
        emit(state.copyWith(pickupAddress: address));
      }
    } catch (e) {
      debugPrint('MapCubit: reverse geocode failed: $e');
    }
  }

  @override
  Future<void> close() {
    _locationSubscription?.cancel();
    return super.close();
  }
}
