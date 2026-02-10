import 'dart:async';
import 'dart:convert';
import 'package:riden_user_app/Config/Routes/app_routes.dart';
import 'package:riden_user_app/Features/Booking/Domain/Entities/ride_request.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/Splash/splash_screen.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Screens/item_home_screen.dart';
import 'package:riden_user_app/Features/Map/Presentation/Screens/send_ride_request_screen.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Screens/on_boarding_screen.dart';
import 'package:riden_user_app/Features/Payment/Presentation/Screens/rider_payment_screen.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/check_ride_request_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/ride_request_cubit.dart';

class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key});

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  final StorageService _storage = sl<StorageService>();
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    handleNavigation();
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  // ignore: prefer_typing_uninitialized_variables
  var data;
  RideRequest? ridedata;

  void handleNavigation() {
    final bool isFirstUser = (_storage.get('Firstuser') ?? false) != true;

    // Always wait for at least one frame to ensure providers are fully mounted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final duration = Duration(seconds: isFirstUser ? 4 : 0);
      _navigationTimer = Timer(duration, () {
        if (!mounted) return;
        if (isFirstUser) {
          goToWithReplacement(const Onboardingscreen());
        } else {
          data = _storage.get('ride_data');
          if (data == null) {
            goToWithReplacement(const ItemHomeScreen());
          } else {
            String rideId = data["rideId"] ?? "";
            context.read<CheckStatusCubit>().checkStatus(rideId);
          }
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Scaffold(
      backgroundColor: Provider.of<ColorNotifires>(context).getbgcolor,
      body: BlocListener<CheckStatusCubit, CheckRideStatusState>(
          listener: (context, state) {
            if (state is CheckRideSuccess) {
              context.read<RideRequestCubit>().loadRideFromHive();

              final bookride = context.read<BookRideRealTimeDataBaseCubit>();
              bookride.updatePickupLatAndLng(
                  pickupAddressLatitude: data["pickLat"].toString(),
                  pickupAddressLongitude: data["pickLng"].toString());
              bookride.updateDropOffLatAndLng(
                  dropoffAddressLatitude: data["dropLat"].toString(),
                  dropoffAddressLongitude: data["dropLng"].toString());

              Map<String, dynamic> vehicle =
                  jsonDecode(_storage.get('selected_vehicle'));
              bookride.updateDropOffAddress(
                  dropoffAddress: data["dropAddress"]);
              bookride.updatePickupAddress(pickupAddress: data["pickAddress"]);

              if (state.status == "accepted") {
                goToWithReplacement(SendRideRequestScreen(
                  selectedVehicleData: vehicle,
                  statusOfRide: "accepted",
                  pickUpOtp: _storage.get("PickOtp"),
                  bookingId: _storage.get("bookingId").toString(),
                  rideId: data["rideId"],
                  paymentUrl: _storage.get("payment_url"),
                ));
              } else if (state.status == "ongoing") {
                goToWithReplacement(SendRideRequestScreen(
                  selectedVehicleData: vehicle,
                  statusOfRide: "ongoing",
                  pickUpOtp: _storage.get("PickOtp"),
                  bookingId: _storage.get("bookingId").toString(),
                  rideId: data["rideId"],
                  paymentUrl: _storage.get("payment_url"),
                ));
              } else if (state.status == "completed" &&
                  state.paymentStatus == "collected") {
                _storage.remove("ride_data");
                goToWithReplacement(const ItemHomeScreen());
              } else if (state.status == "completed" &&
                  state.paymentStatus == "") {
                goToWithReplacement(RiderPaymentScreen(
                  bookingId: _storage.get("bookingId").toString(),
                  rideId: data["rideId"],
                  fare: vehicle["fare"],
                  paymentUrl: _storage.get("payment_url"),
                ));
              } else if (state.status == "rejected") {
                _storage.remove("ride_data");
                _storage.remove("payment_url");
                _storage.remove("PickOtp");
                _storage.remove("bookingId");
                _storage.remove("selected_vehicle");

                goToWithReplacement(const ItemHomeScreen());
              }
            } else if (state is CheckRideFailed) {
              _storage.remove("ride_data");
              _storage.remove("payment_url");
              _storage.remove("PickOtp");
              _storage.remove("bookingId");
              _storage.remove("selected_vehicle");

              goToWithReplacement(const ItemHomeScreen());
            }
          },
          child: const SplashScreen()),
    );
  }
}
