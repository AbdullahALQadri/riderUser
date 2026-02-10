import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ride_on/Core/Models/map_data.dart';
import 'dart:ui' as ui;
import 'package:ride_on/Core/Storage/storage_service.dart';
import 'package:ride_on/Features/Home/Domain/Repositories/i_home_repository.dart';
import 'package:ride_on/Features/Vehicle/Presentation/Cubit/general_cubit.dart';

abstract class DriverNearByState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DriverInitial extends DriverNearByState {}

class DriverLoading extends DriverNearByState {}

class DriverUpdated extends DriverNearByState {
  final List<Map<String, dynamic>>? nearbyDrivers;
  final bool? checkRestart;

  DriverUpdated({this.nearbyDrivers, this.checkRestart});

  @override
  List<Object?> get props => [nearbyDrivers];
}

class DriverUpdatedRestart extends DriverNearByState {
  final List<Map<String, dynamic>> nearbyDrivers;

  DriverUpdatedRestart(this.nearbyDrivers);

  @override
  List<Object?> get props => [nearbyDrivers];
}

class DriverError extends DriverNearByState {
  final String error;
  DriverError(this.error);

  @override
  List<Object?> get props => [error];
}

class DriverNearByCubit extends Cubit<DriverNearByState> {
  final IHomeRepository _repository;
  final StorageService _storage;

  DriverNearByCubit(this._repository, this._storage) : super(DriverInitial());

  Future<void> getNearbyDrivers({
    double? pickupLat,
    double? pickupLng,
    String? vehicleTypeId,
    double? distance,
    bool? checkRestart,
  }) async {
    emit(DriverLoading());
    final rideId = _storage.getString("rideId");

    try {
      final drivers = await _repository.getNearbyDrivers(
        latitude: pickupLat ?? 0.0,
        longitude: pickupLng ?? 0.0,
        radiusKm: distance ?? 15.0,
        itemTypeId: vehicleTypeId ?? '0',
        rideId: rideId,
      );

      final nearestDrivers = drivers
          .map((driver) => driver.toJson())
          .toList();

      final context = WidgetsBinding.instance.rootElement;
      final useMatrixFiltering = context != null &&
          _readCubitValue<UseGoogleSourceDestination>(context) == "1";

      if (useMatrixFiltering && nearestDrivers.isNotEmpty) {
        List<Map<String, dynamic>> finalFilteredDrivers = [];

        final driverChunks = _chunkList(nearestDrivers, 25);

        final futures = driverChunks.map((chunk) async {
          final origins = chunk
              .map((driver) => [
                    (driver['latitude'] as double?) ?? 0.0,
                    (driver['longitude'] as double?) ?? 0.0,
                  ])
              .toList();

          final results = await _repository.getMatrix(
            origins: origins,
            destinations: [
              [pickupLat ?? 0.0, pickupLng ?? 0.0]
            ],
          );

          List<Map<String, dynamic>> filtered = [];
          for (int i = 0; i < chunk.length && i < results.length; i++) {
            final distanceKm =
                (results[i]['distanceMeters'] ?? 0.0) / 1000;
            if (distanceKm <= (distance ?? 15.0)) {
              filtered.add(chunk[i]);
            }
          }
          return filtered;
        }).toList();

        final results = await Future.wait(futures);
        for (var list in results) {
          finalFilteredDrivers.addAll(list);
        }

        emit(DriverUpdated(
            nearbyDrivers: finalFilteredDrivers, checkRestart: checkRestart));

        debugPrint(
            "Filtered ${finalFilteredDrivers.length} drivers within $distance km route using Google Maps Matrix API");
      } else {
        emit(DriverUpdated(
            nearbyDrivers: nearestDrivers, checkRestart: checkRestart));
        debugPrint(
            "Filtered ${nearestDrivers.length} drivers within $distance km route using geoLocation");
      }
    } catch (e) {
      emit(DriverError(e.toString()));
      debugPrint("Error fetching nearby drivers (once): $e");
    }
  }

  String? _readCubitValue<T extends Cubit<SimpleState<String?>>>(
      BuildContext context) {
    try {
      return context.read<T>().state.value;
    } catch (_) {
      return null;
    }
  }

  List<List<T>> _chunkList<T>(List<T> list, int chunkSize) {
    List<List<T>> chunks = [];
    for (var i = 0; i < list.length; i += chunkSize) {
      chunks.add(list.sublist(
          i, i + chunkSize > list.length ? list.length : i + chunkSize));
    }
    return chunks;
  }

  resetNearByDriverState() {
    emit(DriverInitial());
  }
}

abstract class DriverMapState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DriverMapInitial extends DriverMapState {}

class DriverMapLoading extends DriverMapState {
  final Set<MapMarkerData> markers;
  DriverMapLoading(this.markers);

  @override
  List<Object?> get props => [markers];
}

class DriverMapUpdated extends DriverMapState {
  final Set<MapMarkerData> markers;
  DriverMapUpdated(this.markers);

  @override
  List<Object?> get props => [markers];
}

class DriverMapError extends DriverMapState {
  final String error;
  DriverMapError(this.error);

  @override
  List<Object?> get props => [error];
}

class DriverMapCubit extends Cubit<DriverMapState> {
  DriverMapCubit() : super(DriverMapInitial());

  Future<void> updateMapWithNearbyDrivers({
    required BuildContext context,
    required double sourcelat,
    required double sourcelng,
    required double destinationlat,
    required double destinationlng,
    required String pickupImage,
    required String dropOffImage,
    required List<Map<String, dynamic>> nearbyDrivers,
  }) async {
    try {
      final Uint8List markerIconDropOff =
          await getBytesFromAsset(dropOffImage, 15);
      final Uint8List markerIconPickUp =
          await getBytesFromAsset(pickupImage, 15);

      Set<MapMarkerData> markers = {};
      markers.add(MapMarkerData(
        id: 'pickup',
        latitude: sourcelat,
        longitude: sourcelng,
        iconBytes: markerIconPickUp,
        title: 'Pickup Location',
      ));

      markers.add(MapMarkerData(
        id: 'dropoff',
        latitude: destinationlat,
        longitude: destinationlng,
        iconBytes: markerIconDropOff,
        title: 'Dropoff Location',
      ));

      emit(DriverMapUpdated(markers));
    } catch (e) {
      emit(DriverMapError(e.toString()));
    }
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }

  void resetState() {
    emit(DriverMapInitial());
  }
}

abstract class GetPolylineState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GetPolylineInitial extends GetPolylineState {}

class GetPolylineLoading extends GetPolylineState {
  final Set<MapPolylineData> polylines;
  GetPolylineLoading(this.polylines);

  @override
  List<Object?> get props => [polylines];
}

class GetPolylineUpdated extends GetPolylineState {
  final Set<MapPolylineData>? polylines;
  GetPolylineUpdated({this.polylines});

  @override
  List<Object?> get props => [polylines];
}

class GetPolylineUpdatedError extends GetPolylineState {
  final String error;
  GetPolylineUpdatedError(this.error);

  @override
  List<Object?> get props => [error];
}

class GetPolylineCubit extends Cubit<GetPolylineState> {
  final IHomeRepository _repository;

  GetPolylineCubit(this._repository) : super(GetPolylineInitial());

  final Map<String, MapPolylineData> _polylines = {};

  Future<void> getPolyline({
    required double sourcelat,
    required double sourcelng,
    required double destinationlat,
    required double destinationlng,
    required bool isPickupRoute,
  }) async {
    try {
      if (sourcelat == 0.0 ||
          sourcelng == 0.0 ||
          destinationlat == 0.0 ||
          destinationlng == 0.0) {
        emit(GetPolylineUpdatedError("Invalid coordinates"));
        return;
      }

      emit(GetPolylineLoading(_polylines.values.toSet()));

      final result = await _repository.getRouteDirections(
        originLat: sourcelat,
        originLng: sourcelng,
        destLat: destinationlat,
        destLng: destinationlng,
        mode: 'driving',
      );

      final coordinates = result['coordinates'] as List?;

      if (coordinates != null && coordinates.isNotEmpty) {
        final polylineId =
            isPickupRoute ? "DriverPickupToUser" : "DriverDropoffToUser";

        final oppositePolylineId =
            isPickupRoute ? "DriverDropoffToUser" : "DriverPickupToUser";
        _polylines.remove(oppositePolylineId);
        _polylines.remove(polylineId);

        _polylines[polylineId] = MapPolylineData(
          id: polylineId,
          points: coordinates.cast<List<double>>(),
          color: isPickupRoute ? Colors.blue : Colors.green,
          width: 5,
        );

        emit(GetPolylineUpdated(polylines: _polylines.values.toSet()));
      } else {
        emit(GetPolylineUpdatedError("Failed to get polyline"));
      }
    } catch (e) {
      emit(GetPolylineUpdatedError("Exception: $e"));
    }
  }

  Set<MapPolylineData> get currentPolylines => _polylines.values.toSet();

  void resetPolylines() {
    _polylines.clear();
    emit(GetPolylineInitial());
  }
}
