import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:ride_on/Config/Themes/app_colors.dart';
import 'package:ride_on/Config/Themes/app_theme.dart';
import 'package:ride_on/Core/Utils/translate.dart';
import 'package:ride_on/Features/History/Domain/Entities/history_data.dart';

Widget buildLocationSection({required BuildContext context,required Bookings rideData}) {
    return Padding(
      padding: const EdgeInsets.only(left: 25, right: 25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(
                Icons.circle,
                color: greenColor2,
                size: 8,
              ),
              SvgPicture.asset(
                "assets/images/Line.svg",
                height: 65,
                // ignore: deprecated_member_use
                color: grey4,
              ),
              Icon(
                Icons.circle,
                color: redColor,
                size: 8,
              ),
            ],
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rideData.pickupLocation?.address ?? "N/A".translate(context),
                  style: headingBlack(context).copyWith(fontSize: 14),
                  softWrap: true,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 15),
                Text(
                  rideData.dropoffLocation?.address ?? "N/A".translate(context),
                  style: headingBlack(context).copyWith(fontSize: 14),
                  softWrap: true,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
