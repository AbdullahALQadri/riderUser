import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/update_ride_request_parameter.dart';

class BookingSuccessScreen extends StatefulWidget {
  final String rideId;
  const BookingSuccessScreen({super.key, required this.rideId});

  @override
  State<BookingSuccessScreen> createState() => _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends State<BookingSuccessScreen> {
  int time = 2;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  startTimer() {
    // ignore: unused_local_variable
    var timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (time > 0) {
        setState(() {
          time--;
        });
      } else {
        timer.cancel();
        goBack();
        context.read<UpdateRideRequestParameterCubit>().updatePaymentStatus(
            rideId: widget.rideId, paymentStatus: "collected");

        // Navigator.pushNamed(context, RouteName.bottomBar);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Lottie.asset("assets/json/success.json", height: 300),
            Text(
              "Payment Successful".translate(context),
              style: heading1Grey1(context)
                  .copyWith(color: notifires.getGrey2whiteColor),
            ),
            Text(
              "${"You will redirected automatically in".translate(context)} $time ${"sec"}"
                  .translate(context),
              style: regular2(context),
            ),
          ],
        ),
      ),
    );
  }
}
