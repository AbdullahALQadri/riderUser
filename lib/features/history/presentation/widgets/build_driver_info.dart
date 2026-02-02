  import 'package:flutter/material.dart';
import 'package:ride_on/core/utils/common_widget.dart';
import 'package:ride_on/core/utils/theme/theme_style.dart';
import 'package:ride_on/core/utils/translate.dart';
import 'package:ride_on/features/history/domain/entities/history_data.dart';

Widget buildDriverInfo({required BuildContext context, required Bookings? rideData, required BookingRideData? bookingRideData}) {
    final rating =
        double.tryParse(rideData?.reviewRating?.toString() ?? "0") ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Driver avatar
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: Container(
              width: 60,
              height: 60,
              color: Colors.grey[200],
              child: myNetworkImage(bookingRideData?.driver?.driverPhoto ?? ""),
            ),
          ),
          const SizedBox(width: 16),

          // Driver and vehicle info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bookingRideData?.driver?.driverName ?? "",
                  style: heading3Grey1(context)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      bookingRideData?.driver?.driverRating ?? "0.0",
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        bookingRideData?.vehicleDetails?.vehicleNumber ?? "",
                        style: regular(context)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  "${bookingRideData?.vehicleDetails?.vehicleMake ?? ""} - ${bookingRideData?.vehicleDetails?.vehicleModel ?? ""}",
                  style: regular(context).copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      "${"You Rated".translate(context)}:",
                      style: regular2(context),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          Icons.star,
                          size: 18,
                          color:
                              index < rating ? Colors.orange : Colors.grey[300],
                        );
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
