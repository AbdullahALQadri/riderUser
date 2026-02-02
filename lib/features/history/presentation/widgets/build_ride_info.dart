import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ride_on/core/utils/theme/theme_style.dart';
import 'package:ride_on/core/utils/translate.dart';
import 'package:ride_on/features/history/presentation/widgets/ride_info_item.dart';

Widget buildRideInfo({required BuildContext context, required String bookingRideData}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Ride Information".translate(context),
            style: heading3Grey1(context).copyWith(fontSize: 20),
          ),
          const SizedBox(height: 12),
          rideInfoItem(
            context: context,
            icon: Icons.access_time,
            title: "Date & Time",
            value: formatTimestamp(bookingRideData),
          ),
          Row(
            children: [
              Expanded(
                child: rideInfoItem(
                  context: context,
                  icon: Icons.straighten,
                  title: "Distance",
                  value:
                      "$bookingRideData ${"Km".translate(context)}",
                ),
              ),
              Expanded(
                child: rideInfoItem(
                  context: context,
                  icon: Icons.timer,
                  title: "Duration",
                  value:
                      "$bookingRideData ${"mins".translate(context)}",
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
    String formatTimestamp(String isoDate) {
    DateTime dateTime = DateTime.parse(isoDate);
    String formatted = DateFormat('MMM dd, yyyy – h:mm a').format(dateTime);
    return formatted;
  }