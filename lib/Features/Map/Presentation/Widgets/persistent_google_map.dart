import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mb;

import 'package:riden_user_app/Core/Models/map_data.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/get_nearby_drivers_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/set_marker_cubit.dart';

class PersistentGoogleMap extends StatefulWidget {
  final List<double> initialPosition; // [lat, lng]
  final Set<MapMarkerData> markers;
  final Set<MapPolylineData> polylines;
  final bool myLocationEnabled;

  /// NOTE: changed type from GoogleMapController -> MapboxMap
  final Function(mb.MapboxMap) onMapCreated;

  const PersistentGoogleMap({
    super.key,
    required this.initialPosition,
    required this.markers,
    required this.polylines,
    required this.myLocationEnabled,
    required this.onMapCreated,
  });

  @override
  PersistentGoogleMapState createState() => PersistentGoogleMapState();
}

class PersistentGoogleMapState extends State<PersistentGoogleMap> {
  mb.MapboxMap? _mapboxMap;

  mb.PointAnnotationManager? _pointManager;
  mb.PolylineAnnotationManager? _polylineManager;

  Set<MapMarkerData> _currentMarkers = {};
  Set<MapPolylineData> _currentPolylines = {};

  @override
  void initState() {
    super.initState();
    _currentMarkers = widget.markers;
    _currentPolylines = widget.polylines;
  }

  Future<void> _onMapCreated(mb.MapboxMap map) async {
    _mapboxMap = map;
    widget.onMapCreated(map);

    // location puck (blue dot)
    await _mapboxMap!.location.updateSettings(
      mb.LocationComponentSettings(
        enabled: widget.myLocationEnabled,
        pulsingEnabled: widget.myLocationEnabled,
      ),
    );

    _pointManager =
        await _mapboxMap!.annotations.createPointAnnotationManager();
    _polylineManager =
        await _mapboxMap!.annotations.createPolylineAnnotationManager();

    await _syncAnnotations();
  }

  Future<void> _syncAnnotations() async {
    await _syncMarkers(_currentMarkers);
    await _syncPolylines(_currentPolylines);
  }

  Future<void> _syncMarkers(Set<MapMarkerData> markers) async {
    if (_pointManager == null) return;

    await _pointManager!.deleteAll();

    for (final marker in markers) {
      final options = mb.PointAnnotationOptions(
        geometry: mb.Point(
          coordinates: mb.Position(marker.longitude, marker.latitude),
        ),
        iconSize: 1.0,
      );

      // If you have bytes => set as image (PNG bytes)
      if (marker.iconBytes != null) {
        options.image = marker.iconBytes;
      }

      await _pointManager!.create(options);
    }
  }

  Future<void> _syncPolylines(Set<MapPolylineData> polylines) async {
    if (_polylineManager == null) return;

    await _polylineManager!.deleteAll();

    for (final poly in polylines) {
      if (poly.points.isEmpty) continue;

      final coords = poly.points
          .map((p) => mb.Position(p[1], p[0])) // [lat,lng] -> (lng,lat)
          .toList();

      await _polylineManager!.create(
        mb.PolylineAnnotationOptions(
          geometry: mb.LineString(coordinates: coords),
          lineColor: poly.color.value, // ARGB int
          lineWidth: poly.width.toDouble(),
        ),
      );
    }
  }

  /// Fit camera to polyline bounds (best-effort; depends on Mapbox SDK support)
  Future<void> _fitBoundsToPolylines(Set<MapPolylineData> polylines) async {
    if (_mapboxMap == null || polylines.isEmpty) return;

    final allPoints = polylines.expand((p) => p.points).toList();
    if (allPoints.isEmpty) return;

    double minLat = allPoints.first[0];
    double maxLat = allPoints.first[0];
    double minLng = allPoints.first[1];
    double maxLng = allPoints.first[1];

    for (final p in allPoints) {
      minLat = min(minLat, p[0]);
      maxLat = max(maxLat, p[0]);
      minLng = min(minLng, p[1]);
      maxLng = max(maxLng, p[1]);
    }

    // Fallback: fly to center if cameraForCoordinateBounds is not available
    final centerLat = (minLat + maxLat) / 2.0;
    final centerLng = (minLng + maxLng) / 2.0;

    try {
      // Some SDK versions have CoordinateBounds + cameraForCoordinateBounds.
      final bounds = mb.CoordinateBounds(
        southwest: mb.Point(coordinates: mb.Position(minLng, minLat)),
        northeast: mb.Point(coordinates: mb.Position(maxLng, maxLat)),
        infiniteBounds: false,
      );

      // padding in screen pixels
      final padding =
          mb.MbxEdgeInsets(top: 100, left: 60, bottom: 420, right: 60);

      final cam = await _mapboxMap!.cameraForCoordinateBounds(
        bounds,
        padding,
        null, // bearing
        null, // pitch
        null, // reference coordinate
        null, // max zoom
      );

      await _mapboxMap!.easeTo(
        cam,
        mb.MapAnimationOptions(duration: 600),
      );
    } catch (_) {
      await _mapboxMap!.flyTo(
        mb.CameraOptions(
          center: mb.Point(coordinates: mb.Position(centerLng, centerLat)),
          zoom: 13,
        ),
        mb.MapAnimationOptions(duration: 600),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetPolylineCubit, GetPolylineState>(
      builder: (context, polylineState) {
        if (polylineState is GetPolylineUpdated) {
          _currentPolylines = polylineState.polylines ?? {};

          if (_currentPolylines.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await _syncPolylines(_currentPolylines);
              await _fitBoundsToPolylines(_currentPolylines);
            });
          }

          context.read<GetPolylineCubit>().resetPolylines();
        }

        return BlocBuilder<UserMarkerCubit, UserMarkerState>(
          builder: (context, markerState) {
            if (markerState is UserMarkerUpdated) {
              _currentMarkers = markerState.markers;

              WidgetsBinding.instance.addPostFrameCallback((_) async {
                await _syncMarkers(_currentMarkers);
              });
            }

            return mb.MapWidget(
              onMapCreated: _onMapCreated,
              cameraOptions: mb.CameraOptions(
                center: mb.Point(
                  coordinates: mb.Position(
                    widget.initialPosition[1],
                    widget.initialPosition[0],
                  ),
                ),
                zoom: 15,
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _pointManager?.deleteAll();
    _polylineManager?.deleteAll();
    _mapboxMap = null;
    super.dispose();
  }
}
