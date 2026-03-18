import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';
import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';
import 'package:riden_user_app/Features/Sos/Presentation/Screens/sos_screen.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/get_item_price_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/get_nearby_drivers_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/set_marker_cubit.dart';
import 'package:riden_user_app/Features/Payment/Presentation/Screens/rider_payment_screen.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Features/Vehicle/Presentation/Cubit/general_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/get_ride_request_status_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/ride_request_cubit.dart';
import 'package:riden_user_app/Features/Vehicle/Presentation/Cubit/get_vehicle_category_cubit.dart';
import '../widgets/pulsing_circle.dart';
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
  final StorageService _storage = sl<StorageService>();
  final IBookingRepository _bookingRepository = sl<IBookingRepository>();
  final IHomeRepository _homeRepository = sl<IHomeRepository>();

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

  bool isSuccessFirst = false;
  bool isCurrentScreenActive = true;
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
      _storage.put('selected_vehicle', jsonEncode(widget.selectedVehicleData));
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
    try {
      final stateData = context.read<BookRideRealTimeDataBaseCubit>().state;
      final pickupLat =
          double.tryParse(stateData.pickupAddressLatitude) ?? 0.0;
      final pickupLng =
          double.tryParse(stateData.pickupAddressLongitude) ?? 0.0;
      final vehicleTypeId =
          widget.selectedVehicleData["id"]?.toString() ?? "";
      final searchDistance = double.tryParse(
              context.read<LocationAccuracyThresholdCubit>().state.value ??
                  "3") ??
          3.0;

      if (pickupLat == 0.0 && pickupLng == 0.0) {
        showErrorToastMessage("Invalid pickup location. Please go back and try again.");
        return;
      }

      await context.read<DriverNearByCubit>().getNearbyDrivers(
          checkRestart: false,
          pickupLat: pickupLat,
          pickupLng: pickupLng,
          vehicleTypeId: vehicleTypeId,
          distance: searchDistance);
    } catch (e) {
      debugPrint("Error fetching nearby drivers: $e");
      showErrorToastMessage("Failed to search for nearby drivers.");
    }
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
      rideId = _bookingRepository.generateRideId();
    }
    try {
      await context.read<RideRequestCubit>().createDriverData(
          rideId: rideId,
          checkRestart: checkRestart,
          durationForSearch: int.tryParse(
                  context.read<DriverSearchIntervalCubit>().state.value ??
                      "60") ??
              60,
          routeDistance:
              (widget.selectedVehicleData["distance"] ?? "0").toString(),
          context: context,
          nearbyDrivers: nearbyDrivers,
          userId: stateData.userId.toString(),
          userName: stateData.userName,
          pickupLat:
              double.tryParse(stateData.pickupAddressLatitude) ?? 0.0,
          pickupLng:
              double.tryParse(stateData.pickupAddressLongitude) ?? 0.0,
          pickupAddress: stateData.pickupAddress,
          dropoffLat:
              double.tryParse(stateData.dropoffAddressLatitude) ?? 0.0,
          dropoffLng:
              double.tryParse(stateData.dropoffAddressLongitude) ?? 0.0,
          userPhoneNumber: loginModel?.data?.phone ?? "",
          dropoffAddress: stateData.dropoffAddress,
          travelCharges:
              (widget.selectedVehicleData["fare"] ?? "0").toString(),
          routeStatus: "pending",
          userImageUrl: myImage,
          totalTime:
              (widget.selectedVehicleData["duration"] ?? "0").toString());
      setState(() {
        pickLat = double.tryParse(stateData.pickupAddressLatitude) ?? 0.0;
        pickLng = double.tryParse(stateData.pickupAddressLongitude) ?? 0.0;
        dropLat = double.tryParse(stateData.dropoffAddressLatitude) ?? 0.0;
        dropLng = double.tryParse(stateData.dropoffAddressLongitude) ?? 0.0;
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
      pickLat = double.tryParse(stateData.pickupAddressLatitude) ?? 0.0;
      pickLng = double.tryParse(stateData.pickupAddressLongitude) ?? 0.0;
      dropLat = double.tryParse(stateData.dropoffAddressLatitude) ?? 0.0;
      dropLng = double.tryParse(stateData.dropoffAddressLongitude) ?? 0.0;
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

    try {
      await _bookingRepository.updateRideParameters(
        rideId: updatedRideId,
        parameters: {
          'bookingId': upDatedBookingId,
          'status': 'accepted',
        },
      );
      debugPrint("Ride updated successfully.");
    } catch (error) {
      debugPrint("Failed to update ride: $error");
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

    bool useMatrixApi = false;

    if (beforePickUp &&
        context.read<UseGoogleBeforePickupCubit>().state.value.toString() ==
            "1") {
      useMatrixApi = true;
    } else if (!beforePickUp &&
        context.read<UseGoogleAfterPickupCubit>().state.value.toString() ==
            "1") {
      useMatrixApi = true;
    }

    if (useMatrixApi) {
      debugPrint('Fetching using OSRM Matrix API');

      try {
        final results = await _homeRepository.getMatrix(
          origins: [
            [fromLat, fromLng]
          ],
          destinations: [
            [toLat, toLng]
          ],
        );

        if (results.isNotEmpty &&
            (results.first['distanceMeters'] ?? -1) >= 0) {
          final result = results.first;
          final pretty = _formatDistanceAndEta(result['distanceMeters']!,
              durationSeconds: result['durationSeconds']);

          setState(() {
            fetchDistance = pretty['distanceText'] ?? "";
            fetchDuration = pretty['durationText'] ?? "";
          });
        }
      } catch (e) {
        debugPrint('Exception fetching distance/time: $e');
      }
    } else {
      debugPrint('Using Geolocator (approximation)');

      final meters = Geolocator.distanceBetween(fromLat, fromLng, toLat, toLng);
      final pretty = _formatDistanceAndEta(meters, avgSpeedKmph: 40);

      setState(() {
        fetchDistance = pretty['distanceText'] ?? "";
        fetchDuration = pretty['durationText'] ?? "";
      });
    }
  }

  Map<String, String> _formatDistanceAndEta(double meters,
      {double avgSpeedKmph = 40, double? durationSeconds}) {
    final km = meters / 1000.0;

    final int mins;
    if (durationSeconds != null && durationSeconds > 0) {
      mins = (durationSeconds / 60).round().clamp(1, 999);
    } else {
      final hours = km / avgSpeedKmph;
      mins = (hours * 60).round().clamp(1, 999);
    }

    final distanceText = km >= 1
        ? '${km.toStringAsFixed(km < 10 ? 1 : 0)} km'
        : '${meters.toStringAsFixed(0)} m';
    final durationText =
        mins >= 60 ? '${(mins ~/ 60)} hr ${mins % 60} min' : '$mins min';

    return {
      'distanceText': distanceText,
      'durationText': durationText,
    };
  }

  Timer? _distanceTimer;
  double updatedDriverLat = 0.0;
  double updatedDriverLng = 0.0;

  void startAutoDistanceTimer() {
    _distanceTimer?.cancel();
    _distanceTimer = Timer.periodic(
        Duration(
            seconds: int.tryParse(
                    context.read<MinimumHitsTimeToUpdateTime>().state.value ??
                        "60") ??
                60), (timer) {
      if (rideStatus == "ongoing") {
        stopAutoDistanceTimer();
        return;
      }
      _fetchDistanceAndTime(
          fromLat: double.tryParse(context
                  .read<BookRideRealTimeDataBaseCubit>()
                  .state
                  .pickupAddressLatitude) ??
              0.0,
          fromLng: double.tryParse(context
                  .read<BookRideRealTimeDataBaseCubit>()
                  .state
                  .pickupAddressLongitude) ??
              0.0,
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
            seconds: int.tryParse(
                    context.read<MinimumHitsTimeToUpdateTime>().state.value ??
                        "60") ??
                60), (timer) {
      if (rideStatus == "complete") {
        stopAutoDistanceTimer();
        return;
      }
      _fetchDistanceAndTime(
          fromLat: updatedDriverLat,
          fromLng: updatedDriverLng,
          toLat: double.tryParse(context
                  .read<BookRideRealTimeDataBaseCubit>()
                  .state
                  .dropoffAddressLatitude) ??
              0.0,
          toLng: double.tryParse(context
                  .read<BookRideRealTimeDataBaseCubit>()
                  .state
                  .dropoffAddressLongitude) ??
              0.0,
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
            pickLat,
            pickLng,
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
            dropLat,
            dropLng,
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
          lat,
          lng,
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
                      _storage.remove("rideId");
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
                            fare: widget.selectedVehicleData["fare"] ?? "0",
                            paymentUrl: paymentUrl,
                          ),
                        ),
                      );
                    }
                  }),
                  BlocListener<DriverNearByCubit, DriverNearByState>(
                      listener: (context, state) {
                    if (state is DriverUpdated) {
                      if (state.nearbyDrivers == null ||
                          state.nearbyDrivers!.isEmpty) {
                        showErrorToastMessage(
                            "No drivers available nearby. Retrying...");
                        context
                            .read<DriverNearByCubit>()
                            .resetNearByDriverState();
                        Future.delayed(const Duration(seconds: 5), () {
                          if (mounted && otp.isEmpty) {
                            getNearByDrivers();
                          }
                        });
                        return;
                      }

                      context.read<RideRequestCubit>().updateNearByDrivers(
                          nearbyDrivers: state.nearbyDrivers);
                      _initializeRideRequest(
                          nearbyDrivers: state.nearbyDrivers!,
                          checkRestart: state.checkRestart ?? false);

                      context
                          .read<DriverNearByCubit>()
                          .resetNearByDriverState();
                    }

                    if (state is DriverError) {
                      showErrorToastMessage(
                          "Error finding drivers. Retrying...");
                      context
                          .read<DriverNearByCubit>()
                          .resetNearByDriverState();
                      Future.delayed(const Duration(seconds: 5), () {
                        if (mounted && otp.isEmpty) {
                          getNearByDrivers();
                        }
                      });
                    }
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
                            _storage.put("payment_url", paymentUrl);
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
                          _storage.remove("ride_data");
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

      await _bookingRepository.updateRideParameters(
        rideId: rideId,
        parameters: {'status': 'cancelled'},
      );

      final driverIds = await _bookingRepository.queryDriversByRideId(rideId);

      for (var driverId in driverIds) {
        try {
          await _bookingRepository.updateDriverFields(driverId, {
            'ride_request': {},
            'rideStatus': 'available',
          });
          // ignore: empty_catches
        } catch (e) {}
      }

      await _bookingRepository.removeRideRequest(rideId);
    } catch (e) {
      // Failed to cancel ride request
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
          itemId: state.itemId,
          totalFare:
              (widget.selectedVehicleData["fare"] ?? "0").toString(),
          rideId: state.rideId,
          date: formattedDate,
          itemTypeId: selectedItemTypeId,
          estimatedDistance:
              (context.read<GetDistanceRouteCubit>().state.distance ?? 0)
                  .toString(),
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

    _storage.put("PickOtp", pikupOtp);
    _storage.put("bookingId", bookingID);

    if (widget.statusOfRide == "accepted") {
      paymentUrl = _storage.get("payment_url")?.toString() ?? "";
    }

    otp = pikupOtp;
    bookingId = bookingID.toString();
    rideId = rideID.toString();
    _addUserMarker();
    _addDriverMarker();
    _fetchDistanceAndTime(
        fromLat: double.tryParse(context
                .read<BookRideRealTimeDataBaseCubit>()
                .state
                .pickupAddressLatitude) ??
            0.0,
        fromLng: double.tryParse(context
                .read<BookRideRealTimeDataBaseCubit>()
                .state
                .pickupAddressLongitude) ??
            0.0,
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
        toLat: double.tryParse(context
                .read<BookRideRealTimeDataBaseCubit>()
                .state
                .dropoffAddressLatitude) ??
            0.0,
        toLng: double.tryParse(context
                .read<BookRideRealTimeDataBaseCubit>()
                .state
                .dropoffAddressLongitude) ??
            0.0,
        beforePickUp: false);
    context.read<GetPolylineCubit>().resetPolylines();

    context.read<GetPolylineCubit>().getPolyline(
          sourcelat: context.read<RideRequestCubit>().state.acceptedDriverLat,
          sourcelng: context.read<RideRequestCubit>().state.acceptedDriverLng,
          isPickupRoute: false,
          destinationlat: double.tryParse(context
                  .read<BookRideRealTimeDataBaseCubit>()
                  .state
                  .dropoffAddressLatitude) ??
              0.0,
          destinationlng: double.tryParse(context
                  .read<BookRideRealTimeDataBaseCubit>()
                  .state
                  .dropoffAddressLongitude) ??
              0.0,
        );
    startAutoDistanceTimerForDropOff();
  }

  void _fetchDriverLocationFromRealtimeDB(String rideId) async {
    try {
      if (rideId.isEmpty) {
        return;
      }

      final locationData = await _bookingRepository.getDriverLocation(rideId);

      if (locationData == null) return;

      final newLat = locationData['lat'];
      final newLng = locationData['lng'];
      if (newLat == null || newLng == null) return;

      updatedDriverLat = newLat;
      updatedDriverLng = newLng;

      if (newLat == driverLat && newLng == driverLng) return;

      _animateMarkerToNextPosition(driverLat, driverLng, newLat, newLng);
      // ignore: empty_catches
    } catch (e) {}
  }

  void _updateDriverMarkerPosition(double lat, double lng) {
    context.read<UserMarkerCubit>().addOrUpdateMarker(
          lat,
          lng,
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

  void _animateMarkerToNextPosition(
      double currentLat, double currentLng, double nextLat, double nextLng) {
    const int animationDurationMs = 1000;
    const int steps = 20;

    final double latStep = (nextLat - currentLat) / steps;
    final double lngStep = (nextLng - currentLng) / steps;

    int currentStep = 0;
    locationUpdateTimer?.cancel();

    locationUpdateTimer = Timer.periodic(
      const Duration(milliseconds: animationDurationMs ~/ steps),
      (timer) {
        if (currentStep >= steps) {
          timer.cancel();
          setState(() {
            driverLat = nextLat;
            driverLng = nextLng;
          });
          _updateDriverMarkerPosition(driverLat, driverLng);

          return;
        }

        final interpolatedLat = currentLat + latStep * currentStep;
        final interpolatedLng = currentLng + lngStep * currentStep;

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

    final double latitude =
        double.tryParse(rideState.pickupAddressLatitude) ?? 28.6139;
    final double longitude =
        double.tryParse(rideState.pickupAddressLongitude) ?? 77.2090;

    // Collect polyline points from cubit
    final polylineState = context.watch<GetPolylineCubit>().state;
    List<Polyline> polylines = [];
    if (polylineState is GetPolylineUpdated && polylineState.polylines != null) {
      for (final poly in polylineState.polylines!) {
        if (poly.points.isNotEmpty) {
          polylines.add(Polyline(
            points: poly.points
                .map((p) => LatLng(p[0], p[1]))
                .toList(),
            color: poly.color,
            strokeWidth: poly.width.toDouble(),
          ));
        }
      }
    }

    // Collect markers from UserMarkerCubit
    final markerState = context.watch<UserMarkerCubit>().state;
    List<Marker> markers = [];
    if (markerState is UserMarkerUpdated) {
      for (final m in markerState.markers) {
        markers.add(Marker(
          point: LatLng(m.latitude, m.longitude),
          width: 40,
          height: 40,
          child: m.iconBytes != null
              ? Image.memory(m.iconBytes!, width: 40, height: 40)
              : Icon(
                  m.title == 'Driver Location'
                      ? Icons.local_taxi
                      : Icons.location_pin,
                  size: 36,
                  color: m.title == 'Driver Location'
                      ? Colors.black
                      : Colors.red,
                ),
        ));
      }
    }

    return Positioned(
      bottom: 300,
      left: 0,
      right: 0,
      top: 0,
      child: Stack(
        alignment: Alignment.center,
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(latitude, longitude),
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.ridenapp.user',
              ),
              if (polylines.isNotEmpty)
                PolylineLayer(polylines: polylines),
              if (markers.isNotEmpty)
                MarkerLayer(markers: markers),
            ],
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
          "Finding your driver...\nWe're looking for the best match for you!"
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
