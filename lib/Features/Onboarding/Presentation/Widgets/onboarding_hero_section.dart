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
        // Hero image area with modern gradient overlay
        SizedBox(
          height: responsive.hp(42),
          child: Stack(
            children: [
              // Background gradient shape
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFFFF8E1),
                        Color(0xFFFFFDF5),
                        sparkWhite,
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),
              ),

              // Gold accent circle
              Positioned(
                top: -responsive.hp(5),
                left: -responsive.wp(10),
                child: Container(
                  width: responsive.wp(50),
                  height: responsive.wp(50),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        raidenGold.withValues(alpha: 0.12),
                        raidenGold.withValues(alpha: 0.0),
                      ],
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
          padding: EdgeInsets.symmetric(
            horizontal: responsive.wp(8),
            vertical: responsive.hp(2.5),
          ),
          child: Column(
            children: [
              Text(
                "Reliable Rides. Seamless Journeys.".translate(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: responsive.sp(24),
                  fontWeight: FontWeight.w700,
                  color: raidenBlack,
                  height: 1.3,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: responsive.hp(1.5)),
              Text(
                "Book instantly, track live, and relax with verified drivers. Multiple ride types, one stress-free experience."
                    .translate(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: responsive.sp(14),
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
