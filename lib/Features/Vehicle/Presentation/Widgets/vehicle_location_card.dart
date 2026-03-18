import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';

class VehicleLocationCard extends StatelessWidget {
  const VehicleLocationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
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
              text: context
                  .read<BookRideRealTimeDataBaseCubit>()
                  .state
                  .pickupAddress,
              context: context,
            ),
            const SizedBox(height: 10),
            buildLocationRow(
              icon: Icons.location_on_outlined,
              color: Colors.red,
              bgColor: Colors.red.shade100,
              text: context
                  .read<BookRideRealTimeDataBaseCubit>()
                  .state
                  .dropoffAddress,
              context: context,
            ),
          ],
        ),
      ),
    );
  }
}
