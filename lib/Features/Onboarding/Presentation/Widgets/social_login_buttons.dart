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
        Text(
          "Or continue using".translate(context),
          style: regular(context),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              onTap: () {
                context.read<GoogleLoginCubit>().googleLogin();
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: themeColor.withValues(alpha: .3),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SvgPicture.asset("assets/images/google_icon.svg"),
              ),
            ),
            if (Platform.isIOS) const SizedBox(width: 25),
            if (Platform.isIOS)
              InkWell(
                onTap: () {
                  context.read<AppleLoginCubit>().appleLogin();
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: themeColor.withValues(alpha: .3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SvgPicture.asset("assets/images/apple_icon.svg"),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
