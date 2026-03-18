import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/ride_request_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/get_ride_request_status_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Screens/item_home_screen.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';

void showRideCancelBottomSheet({
  required BuildContext context,
  required String bookingId,
  required String statusOfRide,
  required Future<void> Function({required String rideId}) cancelRideRequest,
  required VoidCallback stopAutoDistanceTimer,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: notifires.getbgcolor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (BuildContext context) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.warning_amber, color: themeColor, size: 35),
            const SizedBox(height: 10),
            Text(
              "Are you sure you want to cancel your ride?".translate(context),
              style: heading2Grey1(context),
              textAlign: TextAlign.center,
            ),
            Text(
              "If you cancel now, your current ride request will be aborted."
                  .translate(context),
              style: regular(context),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    isManuallyCancelled = true;
                    sl<StorageService>().remove("ride_data");
                    if (bookingId.isNotEmpty) {
                      context
                          .read<UpdateRideStatusInDatabaseCubit>()
                          .updateRideStatus(
                            bookingId: bookingId,
                            rideStatus: "Cancelled",
                          );
                    }

                    cancelRideRequest(
                        rideId: context.read<RideRequestCubit>().state.rideId);

                    if (statusOfRide.isEmpty) {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    } else {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ItemHomeScreen()),
                        (Route<dynamic> route) => false,
                      );
                      stopAutoDistanceTimer();
                    }
                  },
                  child: Container(
                    alignment: Alignment.center,
                    height: 50,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    decoration: BoxDecoration(
                      color: themeColor,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Text(
                      "Cancel Ride".translate(context),
                      style: regular2(context).copyWith(
                          color: blackColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 25),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    alignment: Alignment.center,
                    height: 50,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    decoration: BoxDecoration(
                      color: notifires.getBoxColor,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Text(
                      "Keep Ride".translate(context),
                      style: regular2(context)
                          .copyWith(color: grey1, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      );
    },
  );
}

void showDriverCancelledRideDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      backgroundColor: Colors.white,
      title: Column(
        children: [
          const Icon(
            Icons.car_crash,
            color: Colors.redAccent,
            size: 50,
          ),
          const SizedBox(height: 10),
          Text(
            "Driver Cancelled Ride".translate(context),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
      content: Text(
        "The driver has unexpectedly cancelled the ride.\n\nWe're sorry for the inconvenience.\nYou can go back to the home screen and request another ride."
            .translate(context),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 14, color: Colors.black54),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        InkWell(
          onTap: () {
            goBack();
            context.read<RideRequestCubit>().resetState();
            context.read<GetRideRequestStatusCubit>().resetState();
            sl<StorageService>().remove("ride_data");
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const ItemHomeScreen(),
              ),
              (Route<dynamic> route) => false,
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.redAccent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.home, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  "Go Home".translate(context),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
