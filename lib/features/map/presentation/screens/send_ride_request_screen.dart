import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:geolocator/geolocator.dart';
import 'package:ride_on/core/extensions/workspace.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
import 'package:ride_on/core/utils/translate.dart';
import 'package:ride_on/features/sos/presentation/screens/sos_widget.dart';
import 'package:ride_on/features/booking/presentation/cubit/book_ride_cubit.dart';
import 'package:ride_on/features/home/presentation/cubit/get_item_price_cubit.dart';
import 'package:ride_on/features/home/presentation/cubit/get_nearby_drivers_cubit.dart';
import 'package:ride_on/features/map/presentation/cubit/set_marker_cubit.dart';
import 'package:ride_on/features/payment/presentation/screens/rider_payment_screen.dart';
import 'package:ride_on/shared/data_store.dart';
import '../../../../core/services/config.dart';
import '../../../../core/utils/common_widget.dart';
import '../../../../core/utils/theme/project_color.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../vehicle/presentation/cubit/general_cubit.dart';
import '../../../booking/presentation/cubit/get_ride_request_status_cubit.dart';
import '../../../booking/presentation/cubit/ride_request_cubit.dart';
import '../../../vehicle/presentation/cubit/get_vehicle_cetgegory_cubit.dart';
import '../widgets/pulsing_circle.dart';
import '../widgets/persistent_google_map.dart';
import '../widgets/screen_tracker.dart';
import '../widgets/countdown_segmented_bar.dart';
import '../widgets/driver_info_card.dart';
import '../widgets/ride_booking_details.dart';
import '../widgets/ride_vehicle_details.dart';
import '../widgets/cancel_ride_bottom_sheet.dart';

class SendRideRequestScreen extends StatefulWidget {
  final Map<String, dynamic> selectedVehicleData;

  final String statusOfRide;
  final String? pickUpOtp, rideId, bookingId, paymentUrl;

  const SendRideRequestScreen(
      {super.key,
      required this.selectedVehicleData,
      required this.statusOfRide,
      this.rideId,
      this.pickUpOtp,
      this.bookingId,
      this.paymentUrl});

  @override
  State<SendRideRequestScreen> createState() => _SendRideRequestScreenState();
}

class _SendRideRequestScreenState extends State<SendRideRequestScreen> {
  double dropLat = 0.0;
  double dropLng = 0.0;
  double pickLat = 0.0;
  double pickLng = 0.0;
  double driverLat = 0.0;
  double driverLng = 0.0;
  String fetchDistance = "";
  String fetchDuration = "";
  String otp = "";
  String rideId = "";
  String bookingId = "";
  String rideStatus = "";
  String paymentUrl = '';

  Set<Polyline> polylines = {};
  Set<Marker> markers = {};
  bool isSuccessFirst = false;
  bool isCurrentScreenActive = true;
  List<LatLng> polylineCoordinates = [];
  int currentPolylineIndex = 0;
  Timer? locationUpdateTimer;
  Timer? fetchTimer;
  @override
  void initState() {
    super.initState();
    ScreenTracker.setCurrentScreen("RideTrackingScreen");
    isManuallyCancelled = false;
    isCurrentScreenActive = true;
    context.read<UserMarkerCubit>().clear();
    context.read<GetPolylineCubit>().resetPolylines();

    if (widget.statusOfRide.isEmpty) {
      getNearByDrivers();
      box.put('selected_vehicle', jsonEncode(widget.selectedVehicleData));
    } else if (widget.statusOfRide == "accepted") {
      setAllLatLang();
      _handleBookRideSuccess(context, widget.pickUpOtp.toString(),
          widget.rideId.toString(), widget.bookingId.toString());
      paymentUrl = widget.paymentUrl ?? "";
    } else if (widget.statusOfRide == "ongoing") {
      setAllLatLang();
      otp = widget.pickUpOtp.toString();
      rideId = widget.rideId.toString();
      bookingId = widget.bookingId.toString();
      rideStatus = widget.statusOfRide;
      paymentUrl = widget.paymentUrl ?? "";

      context
          .read<GetRideRequestStatusCubit>()
          .listenToRouteStatus(rideId: widget.rideId.toString());

      _handleLiveRideSuccess(context);
    }
  }

  Future<void> getNearByDrivers() async {
    final stateData = context.read<BookRideRealTimeDataBaseCubit>().state;
    await context.read<DriverNearByCubit>().getNearbyDrivers(
        checkRestart: false,
        pickupLat: double.parse(stateData.pickupAddressLatitude),
        pickupLng: double.parse(stateData.pickupAddressLongitude),
        vehicleTypeId: widget.selectedVehicleData["id"].toString(),
        distance: double.parse(
            context.read<LocationAccuracyThresholdCubit>().state.value ?? "3"));
  }

  bool isInilize = false;

  Future<void> _initializeRideRequest(
      {required List<Map<String, dynamic>> nearbyDrivers,
      required bool checkRestart}) async {
    final stateData = context.read<BookRideRealTimeDataBaseCubit>().state;
    final rideRequestData = context.read<RideRequestCubit>().state;
    if (checkRestart == true) {
      rideId = rideRequestData.rideId;
    } else {
      if (isInilize) return;
      isInilize = true;
      rideId = FirebaseFirestore.instance.collection('temp').doc().id;
    }
    try {
      await context.read<RideRequestCubit>().createDriverData(
          rideId: rideId,
          checkRestart: checkRestart,
          durationForSearch: int.parse(
              context.read<DriverSearchIntervalCubit>().state.value ?? "60"),
          routeDistance: widget.selectedVehicleData["distance"].toString(),
          context: context,
          nearbyDrivers: nearbyDrivers,
          userId: stateData.userId.toString(),
          userName: stateData.userName,
          pickupLat: double.parse(stateData.pickupAddressLatitude),
          pickupLng: double.parse(stateData.pickupAddressLongitude),
          pickupAddress: stateData.pickupAddress,
          dropoffLat: double.parse(stateData.dropoffAddressLatitude),
          dropoffLng: double.parse(stateData.dropoffAddressLongitude),
          userPhoneNumber: loginModel!.data!.phone!,
          dropoffAddress: stateData.dropoffAddress,
          travelCharges: widget.selectedVehicleData["fare"].toString(),
          routeStatus: "pending",
          userImageUrl: myImage,
          totalTime: widget.selectedVehicleData["duration"].toString());
      setState(() {
        pickLat = double.parse(stateData.pickupAddressLatitude);
        pickLng = double.parse(stateData.pickupAddressLongitude);
        dropLat = double.parse(stateData.dropoffAddressLatitude);
        dropLng = double.parse(stateData.dropoffAddressLongitude);
        driverLat = stateData.acceptedDriverLat;
        driverLng = stateData.acceptedDriverLng;
      });
    } catch (e) {
      debugPrint("Error initializing ride request: $e");
      showErrorToastMessage("Failed to send ride request.");
    }
  }

  void setAllLatLang() {
    final stateData = context.read<BookRideRealTimeDataBaseCubit>().state;
    setState(() {
      pickLat = double.parse(stateData.pickupAddressLatitude);
      pickLng = double.parse(stateData.pickupAddressLongitude);
      dropLat = double.parse(stateData.dropoffAddressLatitude);
      dropLng = double.parse(stateData.dropoffAddressLongitude);
      driverLat = context.read<RideRequestCubit>().state.acceptedDriverLat;
      driverLng = context.read<RideRequestCubit>().state.acceptedDriverLng;
    });
  }

  Future<void> _updateRide(
      {required String updatedRideId, required String upDatedBookingId}) async {
    if (updatedRideId.isEmpty || upDatedBookingId.isEmpty) {
      debugPrint("Invalid rideId or bookingId");
      return;
    }

    final rideRequestRef =
        FirebaseDatabase.instance.ref().child("ride_requests");
    try {
      await rideRequestRef.child(updatedRideId).update({
        'bookingId': upDatedBookingId,
        'status': 'accepted',
      });
      debugPrint("Ride updated successfully.");
    } catch (error) {
      debugPrint("Failed to update ride: $error");
      // showErrorToastMessage("Failed to update ride.");
    }
  }

  Future<void> _fetchDistanceAndTime({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required bool beforePickUp,
  }) async {
    if (fromLat == 0.0 || fromLng == 0.0 || toLat == 0.0 || toLng == 0.0) {
      debugPrint("Invalid coordinates for distance/time fetch");
      return;
    }

    bool useGoogleApi = false;

    if (beforePickUp &&
        context.read<UseGoogleBeforePickupCubit>().state.value.toString() ==
            "1") {
      useGoogleApi = true;
    } else if (!beforePickUp &&
        context.read<UseGoogleAfterPickupCubit>().state.value.toString() ==
            "1") {
      useGoogleApi = true;
    }

    if (useGoogleApi) {
      debugPrint('📍 Fetching using Google Distance Matrix API (with traffic)');

      final url = 'https://maps.googleapis.com/maps/api/distancematrix/json?'
          'origins=$fromLat,$fromLng'
          '&destinations=$toLat,$toLng'
          '&departure_time=now'
          '&traffic_model=best_guess'
          '&mode=driving'
          '&key=${Config.googleKey}';

      try {
        final response = await http.get(Uri.parse(url));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);

          if (data['rows']?.isNotEmpty == true &&
              data['rows'][0]['elements'][0]['status'] == 'OK') {
            final element = data['rows'][0]['elements'][0];
            final distanceText = element['distance']?['text'] ?? '';
            final durationText = element['duration_in_traffic']?['text'] ??
                element['duration']?['text'] ??
                '';

            setState(() {
              fetchDistance = distanceText;
              fetchDuration = durationText;
            });

            debugPrint(
                '✅ Distance: $distanceText | Duration (with traffic): $durationText');
          } else {
            debugPrint('⚠️ Error: ${data['rows'][0]['elements'][0]['status']}');
          }
        } else {
          debugPrint('❌ Failed: ${response.statusCode}');
        }
      } catch (e) {
        debugPrint('❌ Exception fetching distance/time: $e');
      }
    } else {
      debugPrint('📍 Using Geolocator (approximation)');

      final meters = Geolocator.distanceBetween(fromLat, fromLng, toLat, toLng);
      final pretty = _formatDistanceAndEta(meters, avgSpeedKmph: 40);

      setState(() {
        fetchDistance = pretty['distanceText'] ?? "";
        fetchDuration = pretty['durationText'] ?? "";
      });
    }
  }

  Map<String, String> _formatDistanceAndEta(double meters,
      {double avgSpeedKmph = 40}) {
    final km = meters / 1000.0;

    final hours = km / avgSpeedKmph;
    final mins = (hours * 60).round().clamp(1, 999); // at least 1 min

    final distanceText = km >= 1
        ? '${km.toStringAsFixed(km < 10 ? 1 : 0)} km'
        : '${meters.toStringAsFixed(0)} m';
    final durationText =
        mins >= 60 ? '${(mins ~/ 60)} hr ${mins % 60} min' : '$mins min';

    return {
      'distanceText': distanceText,
      'durationText': durationText, // rough
    };
  }

  Timer? _distanceTimer;
  double updatedDriverLat = 0.0;
  double updatedDriverLng = 0.0;

  void startAutoDistanceTimer() {
    _distanceTimer?.cancel();
    _distanceTimer = Timer.periodic(
        Duration(
            seconds: int.parse(
                context.read<MinimumHitsTimeToUpdateTime>().state.value ??
                    "60")), (timer) {
      if (rideStatus == "ongoing") {
        stopAutoDistanceTimer();
        return;
      }
      _fetchDistanceAndTime(
          fromLat: double.parse(context
              .read<BookRideRealTimeDataBaseCubit>()
              .state
              .pickupAddressLatitude),
          fromLng: double.parse(context
              .read<BookRideRealTimeDataBaseCubit>()
              .state
              .pickupAddressLongitude),
          toLat: updatedDriverLat,
          toLng: updatedDriverLng,
          beforePickUp: true);

      setState(() {});
    });
  }

  void startAutoDistanceTimerForDropOff() {
    _distanceTimer?.cancel();
    _distanceTimer = Timer.periodic(
        Duration(
            seconds: int.parse(
                context.read<MinimumHitsTimeToUpdateTime>().state.value ??
                    "60")), (timer) {
      if (rideStatus == "complete") {
        stopAutoDistanceTimer();
        return;
      }
      _fetchDistanceAndTime(
          fromLat: updatedDriverLat,
          fromLng: updatedDriverLng,
          toLat: double.parse(context
              .read<BookRideRealTimeDataBaseCubit>()
              .state
              .dropoffAddressLatitude),
          toLng: double.parse(context
              .read<BookRideRealTimeDataBaseCubit>()
              .state
              .dropoffAddressLongitude),
          beforePickUp: false);

      setState(() {});
    });
  }

  void stopAutoDistanceTimer() {
    _distanceTimer?.cancel();
  }

  final DraggableScrollableController _draggableController =
      DraggableScrollableController();

  void _addUserMarker() {
    if (pickLat != 0.0 && pickLng != 0.0) {
      context.read<UserMarkerCubit>().addOrUpdateMarker(
            LatLng(pickLat, pickLng),
            'User Location',
            'User_marker',
            'assets/images/pickupmarker.png',
            50,
          );
    } else {
      debugPrint('Invalid pickup coordinates');
    }
  }

  void _addDropMarker() {
    if (dropLat != 0.0 && dropLng != 0.0) {
      context.read<UserMarkerCubit>().addOrUpdateMarker(
            LatLng(dropLat, dropLng),
            'Drop Location',
            'drop_marker',
            "assets/images/dropmarker.png",
            50,
          );
    } else {
      debugPrint('Invalid pickup coordinates');
    }
  }

  void _addDriverMarker() {
    final rideRequestState = context.read<RideRequestCubit>().state;
    final lat = rideRequestState.acceptedDriverLat;
    final lng = rideRequestState.acceptedDriverLng;

    context.read<UserMarkerCubit>().addOrUpdateMarker(
          LatLng(lat, lng),
          'Driver Location',
          'driver_marker',
          context.read<RideRequestCubit>().state.acceptedDriverImageUrl,
          120,
        );
  }

  void _fetchPolylines() {
    final rideRequestState = context.read<RideRequestCubit>().state;
    final sourceLat = rideRequestState.acceptedDriverLat;
    final sourceLng = rideRequestState.acceptedDriverLng;

    if (pickLat != 0.0 && pickLng != 0.0) {
      context.read<GetPolylineCubit>().getPolyline(
          sourcelat: sourceLat,
          sourcelng: sourceLng,
          destinationlat: pickLat,
          destinationlng: pickLng,
          isPickupRoute: true);
    } else {
      debugPrint('Invalid coordinates for polyline');
    }
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        backgroundColor: notifires.getbgcolor,
        body: Stack(
          children: [
            _buildMapSection(),
            MultiBlocListener(
                listeners: [
                  BlocListener<GetRideRequestStatusCubit, String>(
                      listener: (context, status) {
                    if (status == "rejected") {
                      box.delete("rideId");
                      showDriverCancelledRideDialog(context);
                      return;
                    }
                    setState(() => rideStatus = status);

                    if (rideStatus.toString() == "ongoing") {
                      _handleLiveRideSuccess(context);
                    } else if (status == "completed") {
                      stopAutoDistanceTimer();
                      fetchTimer?.cancel();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RiderPaymentScreen(
                            bookingId: bookingId,
                            rideId: rideId,
                            fare: widget.selectedVehicleData["fare"] ?? 00,
                            paymentUrl: paymentUrl,
                          ),
                        ),
                      );
                    }
                  }),
                  BlocListener<DriverNearByCubit, DriverNearByState>(
                      listener: (context, state) {
                    if (state is DriverUpdated) {
                      if (state.nearbyDrivers!.isEmpty) {
                        context
                            .read<DriverNearByCubit>()
                            .resetNearByDriverState();
                        return;
                      }

                      context.read<RideRequestCubit>().updateNearByDrivers(
                          nearbyDrivers: state.nearbyDrivers);
                      _initializeRideRequest(
                          nearbyDrivers: state.nearbyDrivers!,
                          checkRestart: state.checkRestart!);

                      context
                          .read<DriverNearByCubit>()
                          .resetNearByDriverState();
                    }

                    if (state is DriverError) {}
                  }),
                ],
                child: BlocBuilder<RideRequestCubit, RideRequestState>(
                  builder: (context, rideRequestState) {
                    if (rideRequestState.isSubmitting &&
                        // ignore: unrelated_type_equality_checks
                        rideRequestState.selectedDriverId != 0) {
                      _handleRideBooking(context, rideRequestState);
                    }
                    if (rideRequestState.rideMessage.isNotEmpty) {
                      showErrorToastMessage(rideRequestState.rideMessage);
                      context.read<RideRequestCubit>().removeRideMessage();
                    }

                    return BlocBuilder<BookRideUserCubit, BookRideUserState>(
                      builder: (context, bookRideState) {
                        if (bookRideState is BookRideUserSuccess &&
                            bookRideState.pikupOtp != null) {
                          context
                              .read<GetRideRequestStatusCubit>()
                              .listenToRouteStatus(
                                  rideId: bookRideState.rideId.toString());
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            paymentUrl = bookRideState.paymentUrl ?? "";
                            box.put("payment_url", paymentUrl);
                            _handleBookRideSuccess(
                                context,
                                bookRideState.pikupOtp.toString(),
                                bookRideState.rideId.toString(),
                                bookRideState.bookingId.toString());
                          });
                          context
                              .read<BookRideUserCubit>()
                              .removeBookRideState();
                        } else if (bookRideState is BookRideUserFailure) {
                          showErrorToastMessage(
                              bookRideState.error ?? "Failed to book ride.");
                          context
                              .read<BookRideUserCubit>()
                              .removeBookRideState();
                          box.delete("ride_data");
                          cancelRideRequest(
                              rideId: context
                                  .read<RideRequestCubit>()
                                  .state
                                  .rideId);
                        }

                        return _buildDraggableSheet(context);
                      },
                    );
                  },
                )),
          ],
        ),
      ),
    );
  }

  Future<void> cancelRideRequest({
    required String rideId,
  }) async {
    try {
      if (rideId.isEmpty) {
        throw Exception('Ride ID cannot be empty');
      }

      final DatabaseReference rideRequestsRef =
          FirebaseDatabase.instance.ref().child('ride_requests');
      final rideRef = rideRequestsRef.child(rideId);

      await rideRef.update({
        'status': 'cancelled',
      });
      final driversRef = FirebaseFirestore.instance.collection('drivers');
      final driverQuery =
          driversRef.where('ride_request.rideId', isEqualTo: rideId);
      final driverSnapshots = await driverQuery.get();

      final matchingDriverCount = driverSnapshots.docs.length;
      for (var doc in driverSnapshots.docs) {
        final driverId = doc.id;
        try {
          await driversRef.doc(driverId).update({
            'ride_request': {}, // Clear ride_request
            'rideStatus': 'available',
          });

          // ignore: empty_catches
        } catch (e) {}
      }

      await rideRef.remove();

      if (matchingDriverCount == 0) {}
    } catch (e) {
      // throw Exception('Failed to cancel ride request: $e');
    }
  }

  bool isRideBooking = false;

  void _handleRideBooking(BuildContext context, RideRequestState state) {
    if (isRideBooking) return;
    isRideBooking = true;
    final stateData = context.read<BookRideRealTimeDataBaseCubit>().state;
    final selectedItemTypeId =
        context.read<VehicleDataUpdateCubit>().state.vehicleSelectedId;
    final formattedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    context.read<BookRideUserCubit>().bookRide(
          context: context,
          itemId: state.itemId,
          totalFare: widget.selectedVehicleData["fare"].toString(),
          rideId: state.rideId,
          date: formattedDate,
          itemTypeId: selectedItemTypeId,
          estimatedDistance:
              context.read<GetDistanceRouteCubit>().state.distance.toString(),
          pickupAddress: stateData.pickupAddress,
          pickupLat: stateData.pickupAddressLatitude,
          pickupLng: stateData.pickupAddressLongitude,
          dropOffAddress: stateData.dropoffAddress,
          dropOffLat: stateData.dropoffAddressLatitude,
          dropOffLng: stateData.dropoffAddressLongitude,
          driverId: state.selectedDriverId.toString(),
          paymentMethod: "Cash",
        );
  }

  void _handleBookRideSuccess(
      BuildContext context, String pikupOtp, String rideID, String bookingID) {
    context
        .read<GetRideRequestStatusCubit>()
        .listenToRouteStatus(rideId: rideID.toString());
    _fetchDriverLocationFromRealtimeDB(rideID);

    if (isSuccessFirst) return;

    isSuccessFirst = true;
    fetchTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _fetchDriverLocationFromRealtimeDB(rideID);
    });
    _updateRide(updatedRideId: rideID, upDatedBookingId: bookingID.toString());

    box.put("PickOtp", pikupOtp);
    box.put("bookingId", bookingID);

    if (widget.statusOfRide == "accepted") {
      paymentUrl = box.get("payment_url") ?? "";
    }

    otp = pikupOtp;
    bookingId = bookingID.toString();
    rideId = rideID.toString();
    _addUserMarker();
    _addDriverMarker();
    _fetchDistanceAndTime(
        fromLat: double.parse(context
            .read<BookRideRealTimeDataBaseCubit>()
            .state
            .pickupAddressLatitude),
        fromLng: double.parse(context
            .read<BookRideRealTimeDataBaseCubit>()
            .state
            .pickupAddressLongitude),
        toLat: context.read<RideRequestCubit>().state.acceptedDriverLat,
        toLng: context.read<RideRequestCubit>().state.acceptedDriverLng,
        beforePickUp: true);
    startAutoDistanceTimer();
    _fetchPolylines();
    setState(() {});
    context.read<BookRideUserCubit>().removeBookRideState();
  }

  bool isLiveRide = false;

  void _handleLiveRideSuccess(BuildContext context) {
    _fetchDriverLocationFromRealtimeDB(rideId);

    if (isLiveRide) return;
    fetchTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _fetchDriverLocationFromRealtimeDB(rideId);
    });
    isLiveRide = true;
    context.read<UserMarkerCubit>().removeMarker("User_marker");
    _addDropMarker();
    _addDriverMarker();
    _fetchDistanceAndTime(
        fromLat: context.read<RideRequestCubit>().state.acceptedDriverLat,
        fromLng: context.read<RideRequestCubit>().state.acceptedDriverLng,
        toLat: double.parse(context
            .read<BookRideRealTimeDataBaseCubit>()
            .state
            .dropoffAddressLatitude),
        toLng: double.parse(
          context
              .read<BookRideRealTimeDataBaseCubit>()
              .state
              .dropoffAddressLongitude,
        ),
        beforePickUp: false);
    context.read<GetPolylineCubit>().resetPolylines();

    context.read<GetPolylineCubit>().getPolyline(
          sourcelat: context.read<RideRequestCubit>().state.acceptedDriverLat,
          sourcelng: context.read<RideRequestCubit>().state.acceptedDriverLng,
          isPickupRoute: false,
          destinationlat: double.parse(context
              .read<BookRideRealTimeDataBaseCubit>()
              .state
              .dropoffAddressLatitude),
          destinationlng: double.parse(context
              .read<BookRideRealTimeDataBaseCubit>()
              .state
              .dropoffAddressLongitude),
        );
    startAutoDistanceTimerForDropOff();
  }

  GoogleMapController? mapController;
  Completer<GoogleMapController> completeController = Completer();
  void zoomIn() {
    mapController?.animateCamera(CameraUpdate.zoomIn());
  }

  void zoomOut() {
    mapController?.animateCamera(CameraUpdate.zoomOut());
  }

  ///fro live tracking

  void _fetchDriverLocationFromRealtimeDB(String rideId) async {
    try {
      if (rideId.isEmpty) {
        return;
      }

      final snapshot = await FirebaseDatabase.instance
          .ref()
          .child('ride_requests')
          .child(rideId)
          .child('driverLocation')
          .once();

      final locationData = snapshot.snapshot.value as Map?;

      if (locationData == null) return;

      final newLat = locationData['lat']?.toDouble();
      final newLng = locationData['lng']?.toDouble();
      updatedDriverLat = newLat;
      updatedDriverLng = newLng;
      if (newLat == null || newLng == null) return;

      if (newLat == driverLat && newLng == driverLng) return;

      final nextPosition = LatLng(newLat, newLng);
      final currentPosition = LatLng(driverLat, driverLng);

      _animateMarkerToNextPosition(currentPosition, nextPosition);
      // ignore: empty_catches
    } catch (e) {}
  }

  void _updateDriverMarkerPosition(double lat, double lng) {
    context.read<UserMarkerCubit>().addOrUpdateMarker(
          LatLng(lat, lng),
          'Driver Location',
          'driver_marker',
          context.read<RideRequestCubit>().state.acceptedDriverImageUrl,
          120,
        );
  }

  @override
  void dispose() {
    fetchTimer?.cancel();
    locationUpdateTimer?.cancel();
    locationUpdateTimer = null;
    fetchTimer = null;
    isCurrentScreenActive = true;
    super.dispose();
  }

// Animate marker to the next position
  void _animateMarkerToNextPosition(LatLng current, LatLng next) {
    const int animationDurationMs = 1000;
    const int steps = 20;

    final double latStep = (next.latitude - current.latitude) / steps;
    final double lngStep = (next.longitude - current.longitude) / steps;

    int currentStep = 0;
    locationUpdateTimer?.cancel();

    locationUpdateTimer = Timer.periodic(
      const Duration(milliseconds: animationDurationMs ~/ steps),
      (timer) {
        if (currentStep >= steps) {
          timer.cancel();
          setState(() {
            driverLat = next.latitude;
            driverLng = next.longitude;
          });
          _updateDriverMarkerPosition(driverLat, driverLng);

          return;
        }

        final interpolatedLat = current.latitude + latStep * currentStep;
        final interpolatedLng = current.longitude + lngStep * currentStep;

        setState(() {
          driverLat = interpolatedLat;
          driverLng = interpolatedLng;
        });

        _updateDriverMarkerPosition(interpolatedLat, interpolatedLng);
        currentStep++;
      },
    );
  }

  Widget _buildMapSection() {
    final rideState = context.read<BookRideRealTimeDataBaseCubit>().state;

    // Safely parse latitude and longitude
    final double latitude = double.tryParse(rideState.pickupAddressLatitude) ??
        28.6139; // default Delhi
    final double longitude =
        double.tryParse(rideState.pickupAddressLongitude) ?? 77.2090;
    return Positioned(
      bottom: 300,
      left: 0,
      right: 0,
      top: 0,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PersistentGoogleMap(
            initialPosition: LatLng(
              latitude,
              longitude,
            ),
            markers: otp.isEmpty ? {} : markers,
            polylines: otp.isEmpty ? {} : polylines,
            myLocationEnabled: false,
            onMapCreated: (controller) {
              if (!completeController.isCompleted) {
                completeController.complete(controller);
                mapController = controller;
              }
            },
          ),
          if (otp.isEmpty) const PulsingCircle(),
        ],
      ),
    );
  }

  Widget _buildDraggableSheet(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _draggableController,
      initialChildSize: 0.5,
      minChildSize: 0.5,
      maxChildSize: 0.85,
      builder: (context, scrollController) {
        return SafeArea(
          bottom: false,
          child: Stack(
            children: [
              rideStatus == "ongoing"
                  ? const SosButtonWidget()
                  : const SizedBox(),
              Positioned(
                top: 50,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20)),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          spreadRadius: 2),
                    ],
                  ),
                  child: ListView(
                    controller: scrollController,
                    children: [
                      _buildDragHandle(),
                      if (rideStatus == "accepted")
                        _buildDriverInfoSection(context)
                      else if (otp.isEmpty)
                        _buildFindingDriverSection(context)
                      else
                        _buildDriverInfoSection(context),
                      _buildBookingDetails(context),
                      _buildRideDetails(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDragHandle() {
    return Center(
      child: Container(
        width: 50,
        height: 5,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildFindingDriverSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Finding your driver...\nWe’re looking for the best match for you!"
              .translate(context),
          textAlign: TextAlign.start,
          style: heading3Grey1(context),
        ),
        const SizedBox(height: 10),
        const CountdownSegmentedBar(),
        const SizedBox(height: 10),
        Divider(color: grey5),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildDriverInfoSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rideStatus == ""
                      ? "Driver on the way".translate(context)
                      : "Reaching".translate(context),
                  style: heading3Grey1(context),
                ),
                Text(
                  fetchDistance.isEmpty
                      ? "Calculating...".translate(context)
                      : "$fetchDistance ${"away".translate(context)}",
                  style: regular(context),
                ),
              ],
            ),
            const Spacer(),
            Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15), color: blackColor),
              child: Text(
                fetchDuration.isEmpty ? "..." : fetchDuration,
                style: heading2(context)
                    .copyWith(color: Colors.white, fontSize: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Divider(color: grey5),
        if (rideStatus != "ongoing") ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Start your ride with PIN".translate(context),
                style: regular(context).copyWith(fontWeight: FontWeight.bold),
              ),
              Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Row(
                  children: List.generate(otp.length, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.all(4),
                      width: 20,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        otp[index],
                        style: regular2(context)
                            .copyWith(color: grey1, fontSize: 14),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
        const DriverInfoCard(),
      ],
    );
  }

  Widget _buildBookingDetails(BuildContext context) {
    return const RideBookingDetails();
  }

  Widget _buildRideDetails(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(
            rideStatus == "ongoing"
                ? "Total Fare".translate(context)
                : "Ride Details".translate(context),
            style: heading3Grey1(context)),
        const SizedBox(height: 10),
        if (rideStatus == "ongoing")
          Row(
            children: [
              Image.asset("assets/images/cashIcon.png", height: 50),
              const Spacer(),
              Text("$currency ${widget.selectedVehicleData["fare"]}",
                  style: heading2(context).copyWith(color: themeColor)),
            ],
          )
        else
          RideVehicleDetails(selectedVehicleData: widget.selectedVehicleData),
        const SizedBox(height: 20),
        if (rideStatus != "ongoing") _buildCancelRideButton(context),
      ],
    );
  }

  Widget _buildCancelRideButton(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => showRideCancelBottomSheet(
            context: context,
            bookingId: bookingId,
            statusOfRide: widget.statusOfRide,
            cancelRideRequest: cancelRideRequest,
            stopAutoDistanceTimer: stopAutoDistanceTimer,
          ),
          child: Container(
            alignment: Alignment.center,
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
            decoration: BoxDecoration(
              color: themeColor,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Text(
              "Cancel Ride".translate(context),
              style: regular2(context)
                  .copyWith(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

