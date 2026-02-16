import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/apple_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/google_login_cubit.dart';

class SocialLoginButtons extends StatelessWidget {
  const SocialLoginButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Divider with "or"
        Row(
          children: [
            Expanded(child: Container(height: 1, color: grey8)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "or".translate(context),
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: 13,
                  color: textSecondaryLight,
                ),
              ),
            ),
            Expanded(child: Container(height: 1, color: grey8)),
          ],
        ),
        const SizedBox(height: 20),

        // Google — full-width outlined pill
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () {
              context.read<GoogleLoginCubit>().googleLogin();
            },
            icon: SvgPicture.asset(
              "assets/images/google_icon.svg",
              width: 20,
              height: 20,
            ),
            label: Text(
              "Continue with Google".translate(context),
              style: TextStyle(
                fontFamily: RaidenTypography.fontFamilyFallback,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: raidenBlack,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: grey7),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              backgroundColor: sparkWhite,
            ),
          ),
        ),

        // Apple — iOS only
        if (Platform.isIOS) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () {
                context.read<AppleLoginCubit>().appleLogin();
              },
              icon: SvgPicture.asset(
                "assets/images/apple_icon.svg",
                width: 20,
                height: 20,
              ),
              label: Text(
                "Continue with Apple".translate(context),
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: raidenBlack,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: grey7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                backgroundColor: sparkWhite,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
