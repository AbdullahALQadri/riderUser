import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';

class RideBookingDetails extends StatelessWidget {
  const RideBookingDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final stateData = context.read<BookRideRealTimeDataBaseCubit>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Booking Details".translate(context),
            style: heading3Grey1(context)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: notifires.getBoxColor,
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildLocationRow(
                icon: Icons.circle,
                color: Colors.green,
                bgColor: Colors.green.shade100,
                text: stateData.pickupAddress,
                context: context,
              ),
              const SizedBox(height: 10),
              buildLocationRow(
                icon: Icons.location_on_outlined,
                color: Colors.red,
                bgColor: Colors.red.shade100,
                text: stateData.dropoffAddress,
                context: context,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
