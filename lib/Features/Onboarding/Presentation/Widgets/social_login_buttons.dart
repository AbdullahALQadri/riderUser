import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/apple_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/google_login_cubit.dart';

class SocialLoginButtons extends StatelessWidget {
  const SocialLoginButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Column(
      children: [
        // Divider with text
        Row(
          children: [
            Expanded(
              child: Container(
                height: 1,
                color: grey7,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: responsive.wp(4)),
              child: Text(
                "Or continue using".translate(context),
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: responsive.sp(13),
                  color: textSecondaryLight,
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: 1,
                color: grey7,
              ),
            ),
          ],
        ),
        SizedBox(height: responsive.hp(2.5)),

        // Social buttons row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SocialButton(
              icon: SvgPicture.asset("assets/images/google_icon.svg",
                  width: 22, height: 22),
              label: "Google",
              onTap: () {
                context.read<GoogleLoginCubit>().googleLogin();
              },
            ),
            if (Platform.isIOS) ...[
              SizedBox(width: responsive.wp(4)),
              _SocialButton(
                icon: SvgPicture.asset("assets/images/apple_icon.svg",
                    width: 22, height: 22),
                label: "Apple",
                onTap: () {
                  context.read<AppleLoginCubit>().appleLogin();
                },
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: RaidenRadius.mdBorder,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.wp(6),
            vertical: responsive.hp(1.5),
          ),
          decoration: BoxDecoration(
            color: sparkWhite,
            borderRadius: RaidenRadius.mdBorder,
            border: Border.all(color: grey7),
            boxShadow: RaidenShadows.elevation1,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              SizedBox(width: responsive.wp(2)),
              Text(
                label,
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: responsive.sp(14),
                  fontWeight: FontWeight.w500,
                  color: raidenBlack,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
