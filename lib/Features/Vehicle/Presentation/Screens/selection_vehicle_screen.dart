import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Models/map_data.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/get_item_price_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/get_nearby_drivers_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Screens/send_ride_request_screen.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/ride_request_cubit.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mb;

import '../Cubit/get_vehicle_category_cubit.dart';
import '../widgets/vehicle_list_item.dart';
import '../widgets/vehicle_location_card.dart';

class SelectionVehicleScreen extends StatefulWidget {
  final Set<MapPolylineData> polylines;
  final List<Map<String, dynamic>> fareList;

  const SelectionVehicleScreen({
    super.key,
    required this.polylines,
    required this.fareList,
  });

  @override
  State<SelectionVehicleScreen> createState() => _SelectionVehicleScreenState();
}

class _SelectionVehicleScreenState extends State<SelectionVehicleScreen> {
  mb.MapboxMap? _mapboxMap;

  mb.PointAnnotationManager? _pointManager;
  mb.PolylineAnnotationManager? _polylineManager;

  bool isLoadingOnMap = false;
  int selectedIdIndex = -1;
  double traveCharge = 0.0;
  int setIndex = -1;

  Map<String, dynamic> selectedVehicleData = {};

  Set<MapPolylineData> _polylines = {};
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isRequestInProgress = false;

  // markers bytes
  Uint8List? _pickupIconBytes;
  Uint8List? _dropoffIconBytes;

  @override
  void initState() {
    super.initState();
    _polylines = widget.polylines;
    selectedIdIndex =
        context.read<VehicleDataUpdateCubit>().state.vehicleSelectedId;

    _loadMarkerBytes();
  }

  Future<void> _loadMarkerBytes() async {
    try {
      _dropoffIconBytes =
          await getBytesFromAsset("assets/images/dropmarker.png", 15);
      _pickupIconBytes =
          await getBytesFromAsset("assets/images/pickupmarker.png", 15);

      // إذا الخريطة كانت جاهزة، ارسم فورًا
      if (_mapboxMap != null) {
        await _syncMapOverlays();
      }
    } catch (e) {
      debugPrint("Failed to load marker bytes: $e");
    }
  }

  Future<void> _onMapCreated(mb.MapboxMap map) async {
    _mapboxMap = map;

    // my location puck
    await _mapboxMap!.location.updateSettings(
      mb.LocationComponentSettings(
        enabled: true,
        pulsingEnabled: true,
      ),
    );

    _pointManager =
        await _mapboxMap!.annotations.createPointAnnotationManager();
    _polylineManager =
        await _mapboxMap!.annotations.createPolylineAnnotationManager();

    await _syncMapOverlays();
  }

  Future<void> _syncMapOverlays() async {
    if (_mapboxMap == null) return;

    await _drawPolylines();
    await _drawPickupDropoffMarkers();
    await _fitMapToBounds();
  }

  Future<void> _drawPickupDropoffMarkers() async {
    if (_pointManager == null) return;

    await _pointManager!.deleteAll();

    final bookRideState = context.read<BookRideRealTimeDataBaseCubit>().state;

    final pickupLat = double.parse(bookRideState.pickupAddressLatitude);
    final pickupLng = double.parse(bookRideState.pickupAddressLongitude);
    final dropLat = double.parse(bookRideState.dropoffAddressLatitude);
    final dropLng = double.parse(bookRideState.dropoffAddressLongitude);

    // Pickup
    await _pointManager!.create(
      mb.PointAnnotationOptions(
        geometry: mb.Point(coordinates: mb.Position(pickupLng, pickupLat)),
        image: _pickupIconBytes,
        iconSize: 1.0,
      ),
    );

    // Dropoff
    await _pointManager!.create(
      mb.PointAnnotationOptions(
        geometry: mb.Point(coordinates: mb.Position(dropLng, dropLat)),
        image: _dropoffIconBytes,
        iconSize: 1.0,
      ),
    );
  }

  Future<void> _drawPolylines() async {
    if (_polylineManager == null) return;

    await _polylineManager!.deleteAll();

    for (final poly in _polylines) {
      if (poly.points.isEmpty) continue;

      final coords = poly.points
          .map((p) => mb.Position(p[1], p[0])) // [lat,lng] -> (lng,lat)
          .toList();

      await _polylineManager!.create(
        mb.PolylineAnnotationOptions(
          geometry: mb.LineString(coordinates: coords),
          lineColor: poly.color.toARGB32(),
          lineWidth: poly.width.toDouble(),
        ),
      );
    }
  }

  Future<void> _fitMapToBounds() async {
    if (_mapboxMap == null) return;

    final allPoints = _polylines.expand((p) => p.points).toList();

    final bookRideState = context.read<BookRideRealTimeDataBaseCubit>().state;
    allPoints.add([
      double.parse(bookRideState.pickupAddressLatitude),
      double.parse(bookRideState.pickupAddressLongitude),
    ]);
    allPoints.add([
      double.parse(bookRideState.dropoffAddressLatitude),
      double.parse(bookRideState.dropoffAddressLongitude),
    ]);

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

    final bounds = mb.CoordinateBounds(
      southwest: mb.Point(coordinates: mb.Position(minLng, minLat)),
      northeast: mb.Point(coordinates: mb.Position(maxLng, maxLat)),
      infiniteBounds: false,
    );

    final padding = mb.MbxEdgeInsets(
      top: 140,
      left: 60,
      // bottom كبير لأن عندك DraggableSheet يغطي نصف الشاشة تقريبًا
      bottom: 420,
      right: 60,
    );

    try {
      // ✅ mapbox 2.18 requires 6 params
      final cam = await _mapboxMap!.cameraForCoordinateBounds(
        bounds,
        padding,
        null, // bearing
        null, // pitch
        null, // reference
        null, // maxZoom
      );

      await _mapboxMap!.easeTo(
        cam,
        mb.MapAnimationOptions(duration: 600),
      );
    } catch (e) {
      debugPrint("cameraForCoordinateBounds failed: $e");

      // fallback: fly to center
      final centerLat = (minLat + maxLat) / 2.0;
      final centerLng = (minLng + maxLng) / 2.0;

      await _mapboxMap!.flyTo(
        mb.CameraOptions(
          center: mb.Point(coordinates: mb.Position(centerLng, centerLat)),
          zoom: 12,
        ),
        mb.MapAnimationOptions(duration: 600),
      );
    }
  }

  @override
  void dispose() {
    _pointManager?.deleteAll();
    _polylineManager?.deleteAll();
    _mapboxMap = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookRideState = context.read<BookRideRealTimeDataBaseCubit>().state;
    final pickupLat = double.parse(bookRideState.pickupAddressLatitude);
    final pickupLng = double.parse(bookRideState.pickupAddressLongitude);

    return PopScope(
      canPop: true,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height / 1.6,
              child: Stack(
                children: [
                  mb.MapWidget(
                    onMapCreated: _onMapCreated,
                    cameraOptions: mb.CameraOptions(
                      center: mb.Point(
                        coordinates: mb.Position(pickupLng, pickupLat),
                      ),
                      zoom: 12,
                    ),
                  ),
                  Positioned(
                    top: 60,
                    left: 30,
                    right: 30,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () {
                            goBack();
                          },
                          child: Container(
                            height: 40,
                            width: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: notifires.getbgcolor,
                              border: Border.all(
                                  color: notifires.getGrey3whiteColor),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 5),
                              child: Icon(
                                Icons.arrow_back,
                                size: 18,
                                color: notifires.getwhiteblackColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: 0.55,
              minChildSize: 0.45,
              maxChildSize: 0.85,
              builder: (context, scrollController) {
                return SafeArea(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(20)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ListView(
                      controller: scrollController,
                      children: [
                        const SizedBox(height: 10),
                        Center(
                          child: Container(
                            width: 50,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Pickup & Drop UI
                        const VehicleLocationCard(),
                        const SizedBox(height: 10),

                        Divider(
                          color: grey5,
                        ),

                        const SizedBox(height: 10),

                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: widget.fareList.length,
                          itemBuilder: (context, index) {
                            final data = widget.fareList[index];
                            final isSelected = selectedIdIndex == data["id"];

                            final fares = context
                                .watch<GetDistanceRouteCubit>()
                                .state
                                .vehicleFares;
                            final hasFares =
                                fares.length > index && fares[index].isNotEmpty;

                            final fare =
                                hasFares ? fares[index]["fare"] ?? "NA" : "NA";
                            final duration = hasFares
                                ? fares[index]["duration"] ?? "NA"
                                : "NA";
                            final distance = hasFares
                                ? fares[index]["distance"] ?? "0"
                                : "0";

                            if (isSelected) {
                              setIndex = index;
                              traveCharge =
                                  double.tryParse(fare.toString()) ?? 0.0;
                            }

                            return VehicleListItem(
                              data: data,
                              isSelected: isSelected,
                              hasFares: hasFares,
                              fare: fare.toString(),
                              duration: duration.toString(),
                              distance: distance.toString(),
                              onTap: () {
                                if (!isSelected) {
                                  setState(() {
                                    setIndex = index;
                                    selectedIdIndex = data["id"]!;
                                    context
                                        .read<VehicleDataUpdateCubit>()
                                        .updateVehicleTypeSelectedId(
                                          data["id"],
                                        );
                                  });
                                }
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          ],
        ),
        bottomNavigationBar: selectedIdIndex != -1
            ? SizedBox(
                height: 75,
                child: Container(
                  padding: const EdgeInsets.only(
                      left: 16, right: 15, bottom: 20, top: 5),
                  color: notifires.getbgcolor,
                  child: CustomsButtons(
                    text: isRequestInProgress
                        ? "Requesting...".translate(context)
                        : "Book Now".translate(context),
                    textColor: blackColor,
                    backgroundColor:
                        isRequestInProgress ? Colors.grey : themeColor,
                    onPressed: () {
                      if (selectedIdIndex == -1 ||
                          setIndex < 0 ||
                          setIndex >= widget.fareList.length) {
                        showErrorToastMessage(
                            "Please select a vehicle type.".translate(context));
                        return;
                      }
                      context.read<BookRideUserCubit>().removeBookRideState();
                      context
                          .read<DriverNearByCubit>()
                          .resetNearByDriverState();
                      context.read<RideRequestCubit>().resetState();
                      sl<StorageService>().remove("rideId");

                      goTo(SendRideRequestScreen(
                        selectedVehicleData: widget.fareList[setIndex],
                        statusOfRide: "",
                      ));
                    },
                  ),
                ),
              )
            : null,
      ),
    );
  }

  void updateRide({String? rideId, String? bookingId}) {
    if (rideId != null &&
        rideId.isNotEmpty &&
        bookingId != null &&
        bookingId.isNotEmpty) {
      sl<IBookingRepository>().updateRideParameters(
        rideId: rideId,
        parameters: {
          'bookingId': bookingId,
          'status': 'Confirmed',
        },
      ).then((_) {
        debugPrint("Ride updated successfully.");
      }).catchError((error) {
        debugPrint("Failed to update ride: $error");
        showErrorToastMessage("Failed to update ride.");
      });
    }
  }
}
