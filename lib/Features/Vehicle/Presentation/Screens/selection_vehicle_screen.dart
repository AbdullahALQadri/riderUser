import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:ride_on/injection_container.dart';
import 'package:ride_on/Features/Booking/Domain/Repositories/i_booking_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide Size;
import 'package:ride_on/Core/Models/map_data.dart';
import 'package:ride_on/Core/Utils/translate.dart';
import 'package:ride_on/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:ride_on/Features/Home/Presentation/Cubit/get_item_price_cubit.dart';
import 'package:ride_on/Features/Home/Presentation/Cubit/get_nearby_drivers_cubit.dart';
import 'package:ride_on/Features/Map/Presentation/Screens/send_ride_request_screen.dart';
import 'package:ride_on/Core/Storage/storage_service.dart';
import 'package:ride_on/Core/Utils/common_widget.dart';
import 'package:ride_on/Config/Themes/app_colors.dart';
import 'package:ride_on/Features/Booking/Presentation/Cubit/ride_request_cubit.dart';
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
  MapboxMap? mapController;
  PointAnnotationManager? _pointAnnotationManager;
  PolylineAnnotationManager? _polylineAnnotationManager;
  bool isLoadingOnMap = false;
  int selectedIdIndex = -1;
  double traveCharge = 0.0;
  int setIndex = -1;

  Map<String, dynamic> selectedVehicleData = {};

  Set<MapPolylineData> _polylines = {};
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isRequestInProgress = false;

  @override
  void initState() {
    super.initState();
    _polylines = widget.polylines;
    selectedIdIndex =
        context.read<VehicleDataUpdateCubit>().state.vehicleSelectedId;
  }

  Future<void> _onMapCreated(MapboxMap mapboxMap) async {
    mapController = mapboxMap;

    // Enable user location puck (blue dot)
    mapboxMap.location.updateSettings(
      LocationComponentSettings(
        enabled: true,
        pulsingEnabled: true,
        puckBearingEnabled: true,
      ),
    );

    _pointAnnotationManager =
        await mapboxMap.annotations.createPointAnnotationManager();
    _polylineAnnotationManager =
        await mapboxMap.annotations.createPolylineAnnotationManager();
    await _addMarkers();
    await _addPolylines();
    _fitMapToBounds();
  }

  Future<void> _addMarkers() async {
    if (_pointAnnotationManager == null) return;
    final Uint8List markerIconDropOff =
        await getBytesFromAsset("assets/images/dropmarker.png", 15);
    Uint8List markerIconPickUp =
        await getBytesFromAsset("assets/images/pickupmarker.png", 15);

    final bookRideState = context.read<BookRideRealTimeDataBaseCubit>().state;
    final pickupLat = double.parse(bookRideState.pickupAddressLatitude);
    final pickupLng = double.parse(bookRideState.pickupAddressLongitude);
    final dropLat = double.parse(bookRideState.dropoffAddressLatitude);
    final dropLng = double.parse(bookRideState.dropoffAddressLongitude);

    final pickupOpts = PointAnnotationOptions(
      geometry: Point(coordinates: Position(pickupLng, pickupLat)),
      iconSize: 1.0,
      textField: 'Pickup Location',
      textOffset: [0, 1.5],
    );
    pickupOpts.image = markerIconPickUp;
    await _pointAnnotationManager!.create(pickupOpts);

    final dropOpts = PointAnnotationOptions(
      geometry: Point(coordinates: Position(dropLng, dropLat)),
      iconSize: 1.0,
      textField: 'Dropoff Location',
      textOffset: [0, 1.5],
    );
    dropOpts.image = markerIconDropOff;
    await _pointAnnotationManager!.create(dropOpts);
  }

  Future<void> _addPolylines() async {
    if (_polylineAnnotationManager == null) return;
    for (final polyline in _polylines) {
      if (polyline.points.isEmpty) continue;
      final coords = polyline.points
          .map((p) => Position(p[1], p[0]))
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

  void _fitMapToBounds() {
    if (mapController == null) return;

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

    mapController!
        .cameraForCoordinateBounds(
      CoordinateBounds(
        southwest: Point(coordinates: Position(minLng, minLat)),
        northeast: Point(coordinates: Position(maxLng, maxLat)),
        infiniteBounds: false,
      ),
      MbxEdgeInsets(top: 80, left: 80, bottom: 80, right: 80),
      null, // bearing
      null, // pitch
      null, // maxZoom
      null, // offset
    )
        .then((cameraOptions) {
      mapController!.flyTo(
          cameraOptions, MapAnimationOptions(duration: 1000, startDelay: 0));
    });
  }

  @override
  void dispose() {
    _pointAnnotationManager = null;
    _polylineAnnotationManager = null;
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
                  MapWidget(
                    cameraOptions: CameraOptions(
                      center: Point(
                          coordinates: Position(pickupLng, pickupLat)),
                      zoom: 12,
                    ),
                    onMapCreated: _onMapCreated,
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
                      if (selectedIdIndex == -1) {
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
                ))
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
