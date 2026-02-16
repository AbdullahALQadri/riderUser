import 'package:flutter/material.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';

class OnboardingHeroSection extends StatelessWidget {
  const OnboardingHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Column(
      children: [
        // Hero image area with neutral gradient
        SizedBox(
          height: responsive.hp(42),
          child: Stack(
            children: [
              // Neutral grey gradient background
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        grey10,
                        grey9,
                        sparkWhite,
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),
              ),

              // Car image
              Positioned(
                bottom: responsive.hp(2),
                left: responsive.wp(5),
                right: responsive.wp(10),
                child: Image.asset(
                  "assets/images/carImage.png",
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),

        // Text content
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          child: Column(
            children: [
              Text(
                "Your ride, on demand.".translate(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: raidenBlack,
                  height: 1.3,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Book instantly, track live, and ride stress-free."
                    .translate(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: 14,
                  color: textSecondaryLight,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
