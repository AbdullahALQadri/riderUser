import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:riden_user_app/Core/Models/map_data.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/get_nearby_drivers_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/set_marker_cubit.dart';

class PersistentGoogleMap extends StatefulWidget {
  final List<double> initialPosition; // [lat, lng]
  final Set<MapMarkerData> markers;
  final Set<MapPolylineData> polylines;
  final bool myLocationEnabled;
  final Function(GoogleMapController) onMapCreated;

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
  GoogleMapController? _mapController;
  Set<Marker> _googleMarkers = {};
  Set<Polyline> _googlePolylines = {};
  Set<MapMarkerData> _currentMarkers = {};
  Set<MapPolylineData> _currentPolylines = {};

  @override
  void initState() {
    super.initState();
    _currentMarkers = widget.markers;
    _currentPolylines = widget.polylines;
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    widget.onMapCreated(controller);
    _syncAnnotations();
  }

  Future<void> _syncAnnotations() async {
    await _syncMarkers(_currentMarkers);
    await _syncPolylines(_currentPolylines);
  }

  Future<void> _syncMarkers(Set<MapMarkerData> markers) async {
    final Set<Marker> newMarkers = {};
    for (final marker in markers) {
      BitmapDescriptor icon = BitmapDescriptor.defaultMarker;
      if (marker.iconBytes != null) {
        icon = BitmapDescriptor.bytes(marker.iconBytes!);
      }
      newMarkers.add(Marker(
        markerId: MarkerId(marker.id),
        position: LatLng(marker.latitude, marker.longitude),
        infoWindow: InfoWindow(title: marker.title),
        icon: icon,
      ));
    }
    if (mounted) {
      setState(() => _googleMarkers = newMarkers);
    }
  }

  Future<void> _syncPolylines(Set<MapPolylineData> polylines) async {
    final Set<Polyline> newPolylines = {};
    for (final polyline in polylines) {
      if (polyline.points.isEmpty) continue;
      final points = polyline.points
          .map((p) => LatLng(p[0], p[1])) // [lat, lng]
          .toList();
      newPolylines.add(Polyline(
        polylineId: PolylineId(polyline.id),
        points: points,
        color: polyline.color,
        width: polyline.width,
      ));
    }
    if (mounted) {
      setState(() => _googlePolylines = newPolylines);
    }
  }

  void _fitBoundsToPolylines(Set<MapPolylineData> polylines) {
    if (_mapController == null || polylines.isEmpty) return;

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

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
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
          return GoogleMap(
            initialCameraPosition: CameraPosition(
              target: LatLng(
                widget.initialPosition[0],
                widget.initialPosition[1],
              ),
              zoom: 15,
            ),
            onMapCreated: _onMapCreated,
            markers: _googleMarkers,
            polylines: _googlePolylines,
            myLocationEnabled: widget.myLocationEnabled,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          );
        });
      },
    );
  }

  @override
  void dispose() {
    _mapController = null;
    super.dispose();
  }
}
