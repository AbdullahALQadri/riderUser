import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/ride_request_cubit.dart';
import 'package:url_launcher/url_launcher.dart';

class DriverInfoCard extends StatelessWidget {
  const DriverInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: notifires.getBoxColor,
        borderRadius: BorderRadius.circular(15),
      ),
      padding: const EdgeInsets.all(12),
      child: BlocBuilder<RideRequestCubit, RideRequestState>(
        builder: (context, state) {
          return Row(
            children: [
              state.acceptedDriverImageUrl.isEmpty
                  ? Icon(CupertinoIcons.profile_circled,
                      color: themeColor, size: 50)
                  : Container(
                      decoration: BoxDecoration(
                        color: notifires.getBoxColor,
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          BoxShadow(
                              color: grey6, blurRadius: 10, spreadRadius: 10)
                        ],
                      ),
                      height: 65,
                      width: 65,
                      child: ClipOval(
                          child: myNetworkImage(state.acceptedDriverImageUrl)),
                    ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.acceptedDriverName,
                        style: regularBlack(context).copyWith(fontSize: 14)),
                    Text("${state.accepteDriverPhoneNumber} ",
                        style: regularBlack(context).copyWith(fontSize: 14)),
                    Text(state.acceptedDriverVechileNumber,
                        style: regular(context).copyWith(fontSize: 14)),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: yelloColor2.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.star, color: yelloColor2, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          state.driverRating,
                          style: regularBlack(context).copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () async {
                      final phone = state.accepteDriverPhoneNumber;
                      final Uri launchUri = Uri(scheme: 'tel', path: phone);

                      if (await canLaunchUrl(launchUri)) {
                        await launchUrl(launchUri);
                      }
                    },
                    child: SvgPicture.asset(
                      "assets/images/call_img.svg",
                      height: 30,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
