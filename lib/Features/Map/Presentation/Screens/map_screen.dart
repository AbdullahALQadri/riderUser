import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/map_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/map_state.dart';

import 'map_result.dart';

/// Uber-like map screen for picking a location.
///
/// - Blue dot: real GPS position with accuracy circle
/// - Red pin: fixed at screen center; map moves under it
/// - Locate-me button to recenter on GPS
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MapCubit(),
      child: const _MapView(),
    );
  }
}

class _MapView extends StatefulWidget {
  const _MapView();

  @override
  State<_MapView> createState() => _MapViewState();
}

class _MapViewState extends State<_MapView> {
  final MapController _controller = MapController();
  bool _didAnimateToFirstFix = false;
  Timer? _idleTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MapCubit>().init(context);
    });
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onPositionChanged(MapCamera camera, bool hasGesture) {
    if (hasGesture) {
      // User is dragging — update pickup to map center
      context.read<MapCubit>().onMapMoved(camera.center);

      // Debounce idle for reverse geocoding
      _idleTimer?.cancel();
      _idleTimer = Timer(const Duration(milliseconds: 600), () {
        if (mounted) {
          context.read<MapCubit>().onMapIdle(camera.center);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<MapCubit, MapState>(
        listenWhen: (prev, curr) {
          // Animate camera on first fix only
          if (!_didAnimateToFirstFix && curr.hasFirstFix && curr.pickupLocation != null) {
            return true;
          }
          // Animate when locate-me sets followUserLocation back to true
          if (curr.followUserLocation && !prev.followUserLocation && curr.currentGpsLocation != null) {
            return true;
          }
          return false;
        },
        listener: (context, state) {
          if (!_didAnimateToFirstFix && state.hasFirstFix && state.pickupLocation != null) {
            _didAnimateToFirstFix = true;
            _controller.move(state.pickupLocation!, 16);
          } else if (state.followUserLocation && state.currentGpsLocation != null) {
            _controller.move(state.currentGpsLocation!, _controller.camera.zoom);
          }
        },
        builder: (context, state) {
          final center = state.pickupLocation ??
              state.currentGpsLocation ??
              MapState.defaultCenter;

          return Stack(
            children: [
              // === MAP ===
              FlutterMap(
                mapController: _controller,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 15,
                  onPositionChanged: _onPositionChanged,
                ),
                children: [
                  // Tile layer
                  TileLayer(
                    urlTemplate:
                        "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    userAgentPackageName: 'com.ridenapp.user',
                  ),

                  // Accuracy circle (blue, semi-transparent)
                  if (state.currentGpsLocation != null && state.accuracy > 0)
                    CircleLayer(
                      circles: [
                        CircleMarker(
                          point: state.currentGpsLocation!,
                          radius: state.accuracy,
                          useRadiusInMeter: true,
                          color: Colors.blue.withValues(alpha: 0.1),
                          borderColor: Colors.blue.withValues(alpha: 0.3),
                          borderStrokeWidth: 1,
                        ),
                      ],
                    ),

                  // Blue dot (GPS location)
                  if (state.currentGpsLocation != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: state.currentGpsLocation!,
                          width: 24,
                          height: 24,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),

              // === RED PIN (fixed at screen center) ===
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 36),
                  child: Icon(
                    Icons.location_pin,
                    size: 48,
                    color: Colors.red,
                  ),
                ),
              ),

              // === LOADING INDICATOR ===
              if (state.status == MapStatus.loading && !state.hasFirstFix)
                const Center(
                  child: CircularProgressIndicator(),
                ),

              // === LOCATE ME BUTTON ===
              Positioned(
                bottom: 200,
                right: 16,
                child: FloatingActionButton.small(
                  heroTag: 'locate_me',
                  backgroundColor: Colors.white,
                  onPressed: () => context.read<MapCubit>().locateMe(),
                  child: Icon(
                    state.followUserLocation
                        ? Icons.my_location
                        : Icons.location_searching,
                    color: Colors.blue,
                  ),
                ),
              ),

              // === BACK BUTTON ===
              Positioned(
                top: MediaQuery.of(context).padding.top + 10,
                left: 16,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    height: 40,
                    width: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.arrow_back, size: 20),
                  ),
                ),
              ),

              // === BOTTOM PANEL ===
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Address display
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: Colors.red, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.pickupAddress ??
                                  "Move map to select location"
                                      .translate(context),
                              style: regular2(context),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (state.pickupAddress == null &&
                              state.pickupLocation != null)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Confirm button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: state.pickupLocation == null
                              ? null
                              : () {
                                  Navigator.pop(
                                    context,
                                    MapPickResult(
                                      point: state.pickupLocation!,
                                      address: state.pickupAddress,
                                    ),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeColor,
                            foregroundColor: blackColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Confirm Location".translate(context),
                            style: heading3Grey1(context)
                                .copyWith(color: blackColor),
                          ),
                        ),
                      ),

                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          state.errorMessage!,
                          style: const TextStyle(
                              color: Colors.red, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Attribution
              Positioned(
                bottom: 160,
                left: 8,
                child: IgnorePointer(
                  child: Text(
                    "\u00a9 OpenStreetMap",
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.black.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
