import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:riden_user_app/Core/Services/location_manager.dart';
import 'package:riden_user_app/Core/Services/location_service.dart';
import 'package:riden_user_app/Core/Services/osrm_routing_service.dart';
import 'package:riden_user_app/Features/Map/Data/Datasources/nominatim_service.dart';

import 'ride_map_state.dart';

class RideMapCubit extends Cubit<RideMapState> {
  final NominatimService _nominatim;
  final LocationManager _locationManager;
  final OsrmRoutingService _routing;

  StreamSubscription? _locationSubscription;

  RideMapCubit({
    NominatimService? nominatim,
    LocationManager? locationManager,
    OsrmRoutingService? routing,
  })  : _nominatim = nominatim ?? NominatimService(),
        _locationManager = locationManager ?? LocationManager(),
        _routing = routing ?? OsrmRoutingService(),
        super(const RideMapState());

  /// Initialize: start location stream, set pickup to current GPS.
  Future<void> init(BuildContext context) async {
    emit(state.copyWith(status: RideMapStatus.loading));

    final available =
        await LocationService().ensureLocationAvailable(context);
    if (!available) {
      emit(state.copyWith(
        status: RideMapStatus.error,
        errorMessage: 'Location not available',
      ));
      return;
    }

    await _locationManager.start();

    _locationSubscription?.cancel();
    _locationSubscription = _locationManager.stateStream.listen((locState) {
      if (locState.error != null) {
        emit(state.copyWith(
          status: RideMapStatus.error,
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
          status: RideMapStatus.ready,
          pickupLocation: isFirstFix ? gpsLatLng : state.pickupLocation,
          followUserLocation: isFirstFix ? true : state.followUserLocation,
        ));

        if (isFirstFix) {
          _reverseGeocode(gpsLatLng, isPickup: true);
        }
      }
    });
  }

  /// Called when the user drags the map and the mode is [RideMapMode.destination].
  Future<void> onMapMoved(LatLng newCenter) async {
    if (state.mode == RideMapMode.destination) {
      emit(state.copyWith(
        destinationLocation: newCenter,
        followUserLocation: false,
        clearDestinationAddress: true,
        clearRoute: true,
      ));
    } else {
      emit(state.copyWith(
        pickupLocation: newCenter,
        followUserLocation: false,
        pickupAddress: null,
        clearRoute: true,
      ));
    }
  }

  /// Called when the user stops dragging (map idle).
  Future<void> onMapIdle(LatLng center) async {
    if (state.mode == RideMapMode.destination) {
      await _reverseGeocode(center, isPickup: false);
      await _fetchRoute();
    } else {
      await _reverseGeocode(center, isPickup: true);
      // If destination exists, re-fetch route with new pickup
      if (state.destinationLocation != null) {
        await _fetchRoute();
      }
    }
  }

  /// Switch to destination mode (map moves destination pin).
  void setDestinationMode() {
    emit(state.copyWith(mode: RideMapMode.destination));
  }

  /// Switch to pickup mode (map moves pickup pin).
  void setPickupMode() {
    emit(state.copyWith(mode: RideMapMode.pickup));
  }

  /// Locate-me button: recenter on current GPS and set as pickup.
  Future<void> locateMe() async {
    final pos = await _locationManager.getCurrentPosition();
    if (pos != null) {
      final gpsLatLng = LatLng(pos.latitude, pos.longitude);
      emit(state.copyWith(
        currentGpsLocation: gpsLatLng,
        pickupLocation: gpsLatLng,
        followUserLocation: true,
        accuracy: pos.accuracy,
        mode: RideMapMode.destination,
      ));
      await _reverseGeocode(gpsLatLng, isPickup: true);
      if (state.destinationLocation != null) {
        await _fetchRoute();
      }
    }
  }

  /// Fetch route from OSRM between pickup and destination.
  Future<void> _fetchRoute() async {
    final pickup = state.pickupLocation;
    final dest = state.destinationLocation;
    if (pickup == null || dest == null) return;

    emit(state.copyWith(isFetchingRoute: true));

    try {
      final result = await _routing.route(
        originLat: pickup.latitude,
        originLng: pickup.longitude,
        destLat: dest.latitude,
        destLng: dest.longitude,
      );

      if (isClosed) return;

      final coords = result['coordinates'] as List<List<double>>?;
      if (coords != null && coords.isNotEmpty) {
        emit(state.copyWith(
          routePoints: coords,
          routeDistanceMeters:
              (result['distanceMeters'] as num?)?.toDouble() ?? 0,
          routeDurationSeconds:
              (result['durationSeconds'] as num?)?.toInt() ?? 0,
          isFetchingRoute: false,
        ));
      } else {
        emit(state.copyWith(
          isFetchingRoute: false,
          clearRoute: true,
        ));
      }
    } catch (e) {
      debugPrint('RideMapCubit: route fetch failed: $e');
      if (!isClosed) {
        emit(state.copyWith(isFetchingRoute: false, clearRoute: true));
      }
    }
  }

  Future<void> _reverseGeocode(LatLng point, {required bool isPickup}) async {
    try {
      final address = await _nominatim.reverseGeocode(point);
      if (!isClosed) {
        if (isPickup) {
          emit(state.copyWith(pickupAddress: address));
        } else {
          emit(state.copyWith(destinationAddress: address));
        }
      }
    } catch (e) {
      debugPrint('RideMapCubit: reverse geocode failed: $e');
    }
  }

  @override
  Future<void> close() {
    _locationSubscription?.cancel();
    return super.close();
  }
}
