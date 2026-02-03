import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide Size;
import 'package:ride_on/Core/Models/map_data.dart';
import 'package:ride_on/Features/Home/Presentation/Cubit/get_nearby_drivers_cubit.dart';
import 'package:ride_on/Features/Map/Presentation/Cubit/set_marker_cubit.dart';

class PersistentGoogleMap extends StatefulWidget {
  final List<double> initialPosition; // [lat, lng]
  final Set<MapMarkerData> markers;
  final Set<MapPolylineData> polylines;
  final bool myLocationEnabled;
  final Function(MapboxMap) onMapCreated;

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
  MapboxMap? _mapboxMap;
  PointAnnotationManager? _pointAnnotationManager;
  PolylineAnnotationManager? _polylineAnnotationManager;
  Set<MapMarkerData> _currentMarkers = {};
  Set<MapPolylineData> _currentPolylines = {};

  @override
  void initState() {
    super.initState();
    _currentMarkers = widget.markers;
    _currentPolylines = widget.polylines;
  }

  void _onMapCreated(MapboxMap mapboxMap) async {
    _mapboxMap = mapboxMap;
    _pointAnnotationManager =
        await mapboxMap.annotations.createPointAnnotationManager();
    _polylineAnnotationManager =
        await mapboxMap.annotations.createPolylineAnnotationManager();

    // Enable user location puck (blue dot)
    if (widget.myLocationEnabled) {
      mapboxMap.location.updateSettings(
        LocationComponentSettings(
          enabled: true,
          pulsingEnabled: true,
          puckBearingEnabled: true,
        ),
      );
    }

    widget.onMapCreated(mapboxMap);
    _syncAnnotations();
  }

  Future<void> _syncAnnotations() async {
    await _syncMarkers(_currentMarkers);
    await _syncPolylines(_currentPolylines);
  }

  Future<void> _syncMarkers(Set<MapMarkerData> markers) async {
    if (_pointAnnotationManager == null) return;
    await _pointAnnotationManager!.deleteAll();
    for (final marker in markers) {
      final options = PointAnnotationOptions(
        geometry:
            Point(coordinates: Position(marker.longitude, marker.latitude)),
        iconSize: 1.0,
        textField: marker.title,
        textOffset: [0, 1.5],
      );
      if (marker.iconBytes != null) {
        options.image = marker.iconBytes;
      }
      await _pointAnnotationManager!.create(options);
    }
  }

  Future<void> _syncPolylines(Set<MapPolylineData> polylines) async {
    if (_polylineAnnotationManager == null) return;
    await _polylineAnnotationManager!.deleteAll();
    for (final polyline in polylines) {
      if (polyline.points.isEmpty) continue;
      final coords = polyline.points
          .map((p) => Position(p[1], p[0])) // Position(lng, lat)
          .toList();
      await _polylineAnnotationManager!.create(
        PolylineAnnotationOptions(
          geometry: LineString(coordinates: coords),
          lineColor: polyline.color.toARGB32(),
          lineWidth: polyline.width.toDouble(),
        ),
      );
    }
  }

  void _fitBoundsToPolylines(Set<MapPolylineData> polylines) {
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

    _mapboxMap!
        .cameraForCoordinateBounds(
      CoordinateBounds(
        southwest: Point(coordinates: Position(minLng, minLat)),
        northeast: Point(coordinates: Position(maxLng, maxLat)),
        infiniteBounds: false,
      ),
      MbxEdgeInsets(top: 100, left: 100, bottom: 100, right: 100),
      null, // bearing
      null, // pitch
      null, // maxZoom
      null, // offset
    )
        .then((cameraOptions) {
      _mapboxMap!.flyTo(
          cameraOptions, MapAnimationOptions(duration: 1000, startDelay: 0));
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetPolylineCubit, GetPolylineState>(
      builder: (context, polylineState) {
        if (polylineState is GetPolylineUpdated) {
          _currentPolylines = polylineState.polylines ?? {};
          if (_currentPolylines.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _syncPolylines(_currentPolylines);
              _fitBoundsToPolylines(_currentPolylines);
            });
          }
          context.read<GetPolylineCubit>().resetPolylines();
        }

        return BlocBuilder<UserMarkerCubit, UserMarkerState>(
            builder: (context, markerState) {
          if (markerState is UserMarkerUpdated) {
            _currentMarkers = markerState.markers;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _syncMarkers(_currentMarkers);
            });
          }
          return MapWidget(
            cameraOptions: CameraOptions(
              center: Point(
                  coordinates: Position(
                widget.initialPosition[1],
                widget.initialPosition[0],
              )),
              zoom: 15,
            ),
            onMapCreated: _onMapCreated,
          );
        });
      },
    );
  }

  @override
  void dispose() {
    _pointAnnotationManager = null;
    _polylineAnnotationManager = null;
    super.dispose();
  }
}
