import 'dart:convert';
import 'package:ride_on/core/utils/translate.dart';
import 'package:ride_on/features/history/domain/entities/history_data.dart';
import 'package:flutter/material.dart';
import 'package:ride_on/features/history/presentation/widgets/build_bill_details_section.dart';
import 'package:ride_on/features/history/presentation/widgets/build_driver_info.dart';
import 'package:ride_on/features/history/presentation/widgets/build_location_section.dart';
import 'package:ride_on/features/history/presentation/widgets/build_map_section.dart';
import 'package:ride_on/features/history/presentation/widgets/build_ride_info.dart';

import '../../../../core/utils/theme/project_color.dart';
import '../../../../core/utils/theme/theme_style.dart';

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
