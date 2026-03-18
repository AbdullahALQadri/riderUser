import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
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
  final MapController _mapController = MapController();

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fitMapToBounds();
    });
  }

  void _fitMapToBounds() {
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

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(
          LatLng(minLat, minLng),
          LatLng(maxLat, maxLng),
        ),
        padding: const EdgeInsets.only(
          top: 80,
          left: 60,
          right: 60,
          bottom: 420,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookRideState = context.read<BookRideRealTimeDataBaseCubit>().state;
    final pickupLat = double.parse(bookRideState.pickupAddressLatitude);
    final pickupLng = double.parse(bookRideState.pickupAddressLongitude);
    final dropLat = double.parse(bookRideState.dropoffAddressLatitude);
    final dropLng = double.parse(bookRideState.dropoffAddressLongitude);

    // Build polylines
    List<Polyline> flutterMapPolylines = [];
    for (final poly in _polylines) {
      if (poly.points.isNotEmpty) {
        flutterMapPolylines.add(Polyline(
          points: poly.points.map((p) => LatLng(p[0], p[1])).toList(),
          color: poly.color,
          strokeWidth: poly.width.toDouble(),
        ));
      }
    }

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
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: LatLng(pickupLat, pickupLng),
                      initialZoom: 12,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                        userAgentPackageName: 'com.ridenapp.user',
                      ),
                      if (flutterMapPolylines.isNotEmpty)
                        PolylineLayer(polylines: flutterMapPolylines),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(pickupLat, pickupLng),
                            width: 30,
                            height: 30,
                            child: Image.asset(
                              'assets/images/pickupmarker.png',
                              width: 30,
                              height: 30,
                            ),
                          ),
                          Marker(
                            point: LatLng(dropLat, dropLng),
                            width: 30,
                            height: 30,
                            child: Image.asset(
                              'assets/images/dropmarker.png',
                              width: 30,
                              height: 30,
                            ),
                          ),
                        ],
                      ),
                    ],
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
