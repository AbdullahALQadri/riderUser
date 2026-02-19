import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:riden_user_app/Core/Services/location_service.dart';
import 'package:riden_user_app/Features/Map/Data/Datasources/nominatim_service.dart';

import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  final NominatimService _nominatim;

  MapCubit({NominatimService? nominatim})
      : _nominatim = nominatim ?? NominatimService(),
        super(MapState.initial());

  /// ✅ عند فتح الصفحة: يجيب GPS + يحدد نقطة + يجيب العنوان
  Future<void> init(BuildContext context) async {
    emit(state.copyWith(status: MapStatus.loading, clearError: true));

    try {
      final available = await LocationService().ensureLocationAvailable(context);
      if (!available) {
        emit(state.copyWith(
          status: MapStatus.ready,
          errorMessage: 'Location not available',
        ));
        return;
      }

      final Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      );

      final LatLng point = LatLng(pos.latitude, pos.longitude);

      // ✅ حرّك السنتر + ضع الماركر فورًا (قبل العنوان)
      emit(state.copyWith(
        center: point,
        selectedPoint: point,
        selectedAddress: null,
        status: MapStatus.loading,
        clearError: true,
      ));

      // ✅ reverse geocode
      final address = await _nominatim.reverseGeocode(point);

      emit(state.copyWith(
        selectedAddress: address,
        status: MapStatus.ready,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MapStatus.error,
        errorMessage: 'Failed to get current location',
      ));
    }
  }

  /// ✅ عند الضغط على الخريطة: يحدد نقطة + يجيب عنوانها
  Future<void> selectPoint(LatLng point) async {
    emit(state.copyWith(
      center: point, // ✅ عشان الخريطة تتحرك للنقطة المختارة
      selectedPoint: point,
      selectedAddress: null,
      status: MapStatus.loading,
      clearError: true,
    ));

    try {
      final address = await _nominatim.reverseGeocode(point);

      emit(state.copyWith(
        selectedAddress: address,
        status: MapStatus.ready,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MapStatus.error,
        errorMessage: 'Failed to fetch address',
      ));
    }
  }

  /// (اختياري) زر "موقعي الحالي"
  Future<void> useMyLocation(BuildContext context) async {
    await init(context);
  }
}
