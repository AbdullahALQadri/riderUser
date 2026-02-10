import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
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
  GoogleMapController? mapController;
  bool isLoadingOnMap = false;
  int selectedIdIndex = -1;
  double traveCharge = 0.0;
  int setIndex = -1;

  Map<String, dynamic> selectedVehicleData = {};

  Set<MapPolylineData> _polylines = {};
  Set<Marker> _googleMarkers = {};
  Set<Polyline> _googlePolylines = {};
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isRequestInProgress = false;

  @override
  void initState() {
    super.initState();
    _polylines = widget.polylines;
    selectedIdIndex =
        context.read<VehicleDataUpdateCubit>().state.vehicleSelectedId;
    _buildGooglePolylines();
    _buildGoogleMarkers();
  }

  Future<void> _buildGoogleMarkers() async {
    final Uint8List markerIconDropOff =
        await getBytesFromAsset("assets/images/dropmarker.png", 15);
    Uint8List markerIconPickUp =
        await getBytesFromAsset("assets/images/pickupmarker.png", 15);

    final bookRideState = context.read<BookRideRealTimeDataBaseCubit>().state;
    final pickupLat = double.parse(bookRideState.pickupAddressLatitude);
    final pickupLng = double.parse(bookRideState.pickupAddressLongitude);
    final dropLat = double.parse(bookRideState.dropoffAddressLatitude);
    final dropLng = double.parse(bookRideState.dropoffAddressLongitude);

    if (mounted) {
      setState(() {
        _googleMarkers = {
          Marker(
            markerId: const MarkerId('pickup'),
            position: LatLng(pickupLat, pickupLng),
            infoWindow: const InfoWindow(title: 'Pickup Location'),
            icon: BitmapDescriptor.bytes(markerIconPickUp),
          ),
          Marker(
            markerId: const MarkerId('dropoff'),
            position: LatLng(dropLat, dropLng),
            infoWindow: const InfoWindow(title: 'Dropoff Location'),
            icon: BitmapDescriptor.bytes(markerIconDropOff),
          ),
        };
      });
    }
  }

  void _buildGooglePolylines() {
    final Set<Polyline> polylines = {};
    for (final polyline in _polylines) {
      if (polyline.points.isEmpty) continue;
      final points = polyline.points.map((p) => LatLng(p[0], p[1])).toList();
      polylines.add(Polyline(
        polylineId: PolylineId(polyline.id),
        points: points,
        color: polyline.color,
        width: polyline.width,
      ));
    }
    _googlePolylines = polylines;
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _fitMapToBounds();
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

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 80),
    );
  }

  @override
  void dispose() {
    mapController = null;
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
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: LatLng(pickupLat, pickupLng),
                      zoom: 12,
                    ),
                    onMapCreated: _onMapCreated,
                    markers: _googleMarkers,
                    polylines: _googlePolylines,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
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
