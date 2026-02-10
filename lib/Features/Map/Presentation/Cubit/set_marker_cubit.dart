// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:ui' as ui;
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Models/map_data.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';
import 'package:riden_user_app/Features/Map/Domain/Repositories/i_map_repository.dart';

abstract class MarkerState extends Equatable {
  @override
  List<Object?> get props => [];
}

class MarkerInitial extends MarkerState {}

class MarkerUpdated extends MarkerState {
  final Set<MapMarkerData> markers;

  MarkerUpdated({required this.markers});

  @override
  List<Object?> get props => [markers];
}

class MarkerCubit extends Cubit<MarkerState> {
  MarkerCubit() : super(MarkerInitial());

  final Set<MapMarkerData> _markers = {};

  void addOrUpdateMarker(double latitude, double longitude, String title,
      String markerId, String image, int size) async {
    final Uint8List markerIcon = await getBytesFromAsset(image, size);

    _markers.removeWhere((m) => m.id == markerId);
    _markers.add(MapMarkerData(
      id: markerId,
      latitude: latitude,
      longitude: longitude,
      title: title,
      iconBytes: markerIcon,
    ));

    emit(MarkerUpdated(markers: _markers));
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

  void resetMarker() {
    emit(MarkerInitial());
  }
}

abstract class GetUpdatedLocationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GetUpdatedLocationInitial extends GetUpdatedLocationState {}

class GetUpdatedLocationUpdated extends GetUpdatedLocationState {
  final double lat;
  final double lng;

  GetUpdatedLocationUpdated({
    required this.lat,
    required this.lng,
  });

  @override
  List<Object?> get props => [
        lat,
        lng,
      ];
}

class GetUpdatedLocationCubit extends Cubit<GetUpdatedLocationState> {
  final IMapRepository _repository;

  GetUpdatedLocationCubit(this._repository)
      : super(GetUpdatedLocationInitial());

  StreamSubscription<Driver?>? _driverLocationSubscription;

  void updateDriverLocation({int? selectedDriverId}) {
    if (selectedDriverId == null) return;

    _driverLocationSubscription?.cancel();

    _driverLocationSubscription = _repository
        .watchDriverLocation(selectedDriverId.toString())
        .listen((driver) {
      if (driver != null &&
          driver.latitude != null &&
          driver.longitude != null) {
        emit(GetUpdatedLocationUpdated(
          lat: driver.latitude!,
          lng: driver.longitude!,
        ));
      }
    }, onError: (error) {
      //
    });
  }

  void resetLocation() {
    _driverLocationSubscription?.cancel();
    emit(GetUpdatedLocationInitial());
  }

  @override
  Future<void> close() {
    _driverLocationSubscription?.cancel();
    return super.close();
  }
}

abstract class UserMarkerState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UserMarkerInitial extends UserMarkerState {}

class UserMarkerUpdated extends UserMarkerState {
  final Set<MapMarkerData> markers;

  UserMarkerUpdated({required this.markers});

  @override
  List<Object?> get props => [markers];
}

class UserMarkerCubit extends Cubit<UserMarkerState> {
  UserMarkerCubit() : super(UserMarkerInitial());

  final Set<MapMarkerData> _markers = {};

  Future<void> addOrUpdateMarker(
    double latitude,
    double longitude,
    String title,
    String markerId,
    String iconPath,
    int size,
  ) async {
    Uint8List markerIcon;

    if (title.toString() == "Driver Location") {
      markerIcon = await createCustomMarkerImage(iconPath);
    } else {
      markerIcon = await getBytesFromAsset(iconPath, size);
    }
    _markers.removeWhere((marker) => marker.id == markerId);
    _markers.add(MapMarkerData(
      id: markerId,
      latitude: latitude,
      longitude: longitude,
      title: title,
      iconBytes: markerIcon,
    ));
    emit(UserMarkerUpdated(markers: _markers));
  }

  void removeMarker(String markerId) {
    _markers.removeWhere((marker) => marker.id == markerId);
    emit(UserMarkerUpdated(markers: _markers));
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

  void clear() {
    emit(UserMarkerInitial());
    removeMarker("User_marker");
    removeMarker("drop_marker");
    removeMarker("driver_marker");
  }
}
