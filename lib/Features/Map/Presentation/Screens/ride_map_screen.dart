import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Config/Routes/app_routes.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/ride_map_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/ride_map_state.dart';
import 'package:riden_user_app/Features/Map/Presentation/Screens/loading_nearby_search_screen.dart';

/// Map-based ride request screen.
///
/// - Pickup auto-set to current GPS (blue dot + green pin).
/// - User drags map to set destination (red pin at center).
/// - Polyline drawn between pickup and destination via OSRM.
/// - "Search for a driver" button enabled only when destination & route exist.
class RideMapScreen extends StatelessWidget {
  const RideMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RideMapCubit(),
      child: const _RideMapView(),
    );
  }
}

class _RideMapView extends StatefulWidget {
  const _RideMapView();

  @override
  State<_RideMapView> createState() => _RideMapViewState();
}

class _RideMapViewState extends State<_RideMapView> {
  final MapController _controller = MapController();
  bool _didAnimateToFirstFix = false;
  Timer? _idleTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RideMapCubit>().init(context);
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
      context.read<RideMapCubit>().onMapMoved(camera.center);

      _idleTimer?.cancel();
      _idleTimer = Timer(const Duration(milliseconds: 600), () {
        if (mounted) {
          context.read<RideMapCubit>().onMapIdle(camera.center);
        }
      });
    }
  }

  void _onSearchForDriver(RideMapState state) {
    final bookRide = context.read<BookRideRealTimeDataBaseCubit>();

    // Set pickup data
    bookRide.updatePickupAddress(pickupAddress: state.pickupAddress ?? '');
    bookRide.updatePickupLatAndLng(
      pickupAddressLatitude: state.pickupLocation!.latitude.toString(),
      pickupAddressLongitude: state.pickupLocation!.longitude.toString(),
    );

    // Set dropoff data
    bookRide
        .updateDropOffAddress(dropoffAddress: state.destinationAddress ?? '');
    bookRide.updateDropOffLatAndLng(
      dropoffAddressLatitude: state.destinationLocation!.latitude.toString(),
      dropoffAddressLongitude: state.destinationLocation!.longitude.toString(),
    );

    goTo(const LoadingNearbySearchScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<RideMapCubit, RideMapState>(
        listenWhen: (prev, curr) {
          if (!_didAnimateToFirstFix &&
              curr.hasFirstFix &&
              curr.pickupLocation != null) {
            return true;
          }
          if (curr.followUserLocation &&
              !prev.followUserLocation &&
              curr.currentGpsLocation != null) {
            return true;
          }
          return false;
        },
        listener: (context, state) {
          if (!_didAnimateToFirstFix &&
              state.hasFirstFix &&
              state.pickupLocation != null) {
            _didAnimateToFirstFix = true;
            _controller.move(state.pickupLocation!, 16);
          } else if (state.followUserLocation &&
              state.currentGpsLocation != null) {
            _controller.move(
                state.currentGpsLocation!, _controller.camera.zoom);
          }
        },
        builder: (context, state) {
          final center = state.pickupLocation ??
              state.currentGpsLocation ??
              RideMapState.defaultCenter;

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
                  TileLayer(
                    urlTemplate:
                        "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    userAgentPackageName: 'com.ridenapp.user',
                  ),

                  // Accuracy circle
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

                  // Blue GPS dot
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
                              border: Border.all(color: Colors.white, width: 3),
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

                  // Pickup marker (green pin) - shown when in destination mode
                  if (state.pickupLocation != null &&
                      state.mode == RideMapMode.destination)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: state.pickupLocation!,
                          width: 40,
                          height: 40,
                          alignment: Alignment.topCenter,
                          child: const Icon(
                            Icons.location_pin,
                            size: 40,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),

                  // Destination marker (red pin) - shown when destination exists and in pickup mode
                  if (state.destinationLocation != null &&
                      state.mode == RideMapMode.pickup)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: state.destinationLocation!,
                          width: 40,
                          height: 40,
                          alignment: Alignment.topCenter,
                          child: const Icon(
                            Icons.location_pin,
                            size: 40,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),

                  // Route polyline
                  if (state.hasRoute)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: state.routePoints!
                              .map((p) => LatLng(p[0], p[1]))
                              .toList(),
                          color: raidenGold,
                          strokeWidth: 5,
                        ),
                      ],
                    ),
                ],
              ),

              // === CENTER PIN (active mode indicator) ===
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 36),
                  child: Icon(
                    Icons.location_pin,
                    size: 48,
                    color: state.mode == RideMapMode.destination
                        ? Colors.red
                        : Colors.green,
                  ),
                ),
              ),

              // === LOADING INDICATOR ===
              if (state.status == RideMapStatus.loading && !state.hasFirstFix)
                const Center(child: CircularProgressIndicator()),

              // === LOCATE ME BUTTON ===
              Positioned(
                bottom: 320,
                right: 16,
                child: FloatingActionButton.small(
                  heroTag: 'ride_locate_me',
                  backgroundColor: Colors.white,
                  onPressed: () => context.read<RideMapCubit>().locateMe(),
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
                child: _buildBottomPanel(state),
              ),

              // === Attribution ===
              Positioned(
                bottom: 300,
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

  Widget _buildBottomPanel(RideMapState state) {
    final bool canSearch = state.hasRoute &&
        state.pickupLocation != null &&
        state.destinationLocation != null &&
        !state.isFetchingRoute;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: grey4,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Pickup row
            _buildAddressRow(
              icon: Icons.radio_button_checked,
              iconColor: Colors.green,
              label: "Pickup".translate(context),
              address: state.pickupAddress ??
                  "Getting your location...".translate(context),
              isLoading: state.pickupAddress == null && state.hasFirstFix,
              isActive: state.mode == RideMapMode.pickup,
              onTap: () => context.read<RideMapCubit>().setPickupMode(),
            ),

            // Connector line
            Padding(
              padding: const EdgeInsets.only(left: 15),
              child: Row(
                children: [
                  Container(
                    width: 2,
                    height: 24,
                    color: Colors.grey.shade300,
                  ),
                ],
              ),
            ),

            // Destination row
            _buildAddressRow(
              icon: Icons.location_on,
              iconColor: Colors.red,
              label: "Drop-off".translate(context),
              address: state.destinationAddress ??
                  "Move map to set destination".translate(context),
              isLoading: state.destinationLocation != null &&
                  state.destinationAddress == null,
              isActive: state.mode == RideMapMode.destination,
              onTap: () => context.read<RideMapCubit>().setDestinationMode(),
            ),

            const SizedBox(height: 8),

            // Route info
            if (state.hasRoute && !state.isFetchingRoute) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.route, size: 16, color: grey4),
                    const SizedBox(width: 6),
                    Text(
                      _formatDistance(state.routeDistanceMeters ?? 0),
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: 13,
                        color: textSecondaryLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.access_time, size: 16, color: grey4),
                    const SizedBox(width: 4),
                    Text(
                      _formatDuration(state.routeDurationSeconds ?? 0),
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: 13,
                        color: textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Route loading indicator
            if (state.isFetchingRoute)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Calculating route...".translate(context),
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: 13,
                        color: textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),

            // Search for driver button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: canSearch ? () => _onSearchForDriver(state) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: raidenGold,
                  foregroundColor: raidenBlack,
                  disabledBackgroundColor: grey8,
                  disabledForegroundColor: grey4,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  "Search for a driver".translate(context),
                  style: TextStyle(
                    fontFamily: RaidenTypography.fontFamilyFallback,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            if (state.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                state.errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAddressRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String address,
    required bool isLoading,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isActive
              ? raidenGold.withValues(alpha: 0.08)
              : Colors.transparent,
          border: isActive
              ? Border.all(color: raidenGold.withValues(alpha: 0.3))
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: RaidenTypography.fontFamilyFallback,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: grey4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    address,
                    style: TextStyle(
                      fontFamily: RaidenTypography.fontFamilyFallback,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: raidenBlack,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isLoading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) {
      return '$seconds s';
    }
    final minutes = seconds ~/ 60;
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}m';
  }
}
