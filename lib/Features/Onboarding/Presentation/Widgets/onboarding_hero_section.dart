import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';

class OnboardingHeroSection extends StatelessWidget {
  const OnboardingHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.38,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: SvgPicture.asset(
                  "assets/images/EllipseCircle.svg",
                  height: MediaQuery.of(context).size.height * 0.38,
                  fit: BoxFit.fill,
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 40,
                child: Padding(
                  padding:
                      const EdgeInsets.only(left: 30, right: 20, bottom: 30),
                  child: Image.asset("assets/images/carImage.png"),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Column(
            children: [
              Text(
                "Reliable Rides. Seamless Journeys.".translate(context),
                textAlign: TextAlign.center,
                style: largeHeadingMedium.copyWith(fontSize: 26),
              ),
              const SizedBox(height: 12),
              Text(
                "Book instantly, track live, and relax with verified drivers. Multiple ride types, one stress-free experience."
                    .translate(context),
                textAlign: TextAlign.center,
                style: smallHeadingMedium.copyWith(
                  color: notifires.getGrey2whiteColor,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
