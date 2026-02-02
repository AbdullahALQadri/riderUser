import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ride_on/core/utils/common_widget.dart';
import 'package:ride_on/core/utils/theme/project_color.dart';
import 'package:ride_on/core/utils/theme/theme_style.dart';
import 'package:ride_on/core/utils/translate.dart';
import 'package:ride_on/features/booking/presentation/cubit/book_ride_cubit.dart';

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
