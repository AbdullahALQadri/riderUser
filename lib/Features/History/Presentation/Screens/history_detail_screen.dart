import 'dart:convert';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/History/Domain/Entities/history_data.dart';
import 'package:flutter/material.dart';
import 'package:riden_user_app/Features/History/Presentation/Widgets/build_bill_details_section.dart';
import 'package:riden_user_app/Features/History/Presentation/Widgets/build_driver_info.dart';
import 'package:riden_user_app/Features/History/Presentation/Widgets/build_location_section.dart';
import 'package:riden_user_app/Features/History/Presentation/Widgets/build_map_section.dart';
import 'package:riden_user_app/Features/History/Presentation/Widgets/build_ride_info.dart';

import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

class HistoryDetailScreen extends StatefulWidget {
  final Bookings? rideData;

  const HistoryDetailScreen({super.key, this.rideData});

  @override
  State<HistoryDetailScreen> createState() => _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends State<HistoryDetailScreen> {
  static const double _mapHeight = 250;
  static const double _iconSize = 25;
  static const double _statusFontSize = 14;
  static const EdgeInsets _horizontalPadding =
      EdgeInsets.symmetric(horizontal: 25);

  BookingRideData? bookingRideData;
  @override
  void initState() {
    super.initState();
    getData();
  }

  void getData() {
    try {
      Map<String, dynamic> json =
          jsonDecode(widget.rideData!.rideData.toString());
      bookingRideData = BookingRideData.fromMap(json);
    } catch (e) {
      //
    }
  }

  Color getStatusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return greenColor2;
      case 'cancelled':
        return redColor;
      case 'pending':
        return Colors.yellow.shade700;
      default:
        return grey4;
    }
  }

  Color getStatusColor(String status) {
    return status.toLowerCase() == 'completed' ? whiteColor : Colors.black87;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.rideData == null) {
      return Scaffold(
        backgroundColor: whiteColor,
        body: Center(
          child: Text(
            "No ride data available".translate(context),
            style: headingBlack(context),
            semanticsLabel: "No ride data available".translate(context),
          ),
        ),
      );
    }

    final rideData = widget.rideData!;

    return Scaffold(
      backgroundColor: whiteColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildMapSection(
                context: context,
                rideData: rideData,
                mapHeight: _mapHeight,
                iconSize: _iconSize,
                statusFontSize: _statusFontSize),
            const SizedBox(height: 24),
            buildLocationSection(context: context, rideData: rideData),
            const SizedBox(height: 30),
            bookingRideData != null
                ? buildRideInfo(
                    context: context,
                    bookingRideData: bookingRideData?.timestamp ?? "")
                : const SizedBox(),
            const SizedBox(height: 20),
            bookingRideData != null ? Divider(color: grey5) : const SizedBox(),
            bookingRideData != null
                ? buildDriverInfo(
                    context: context,
                    rideData: rideData,
                    bookingRideData: bookingRideData)
                : const SizedBox(),
            Divider(color: grey5),
            const SizedBox(height: 15),
            buildBillDetailsSection(
                context: context,
                rideData: rideData,
                horizontalPadding: _horizontalPadding),
          ],
        ),
      ),
    );
  }

// Driver info card widget
}
