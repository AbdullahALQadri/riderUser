import 'package:flutter/material.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';

Widget otpTextField(
    {required BuildContext context,
    required TextEditingController otp,
    Function()? onTap}) {
  final responsive = Responsive.of(context);

  return TextFormField(
    onTap: onTap,
    style: TextStyle(
      fontFamily: RaidenTypography.fontFamilyFallback,
      fontSize: responsive.sp(22),
      fontWeight: FontWeight.w600,
      color: raidenBlack,
      letterSpacing: 8,
    ),
    controller: otp,
    textAlign: TextAlign.center,
    keyboardType: TextInputType.number,
    onChanged: ((value) {}),
    decoration: InputDecoration(
      filled: true,
      fillColor: grey9,
      contentPadding: EdgeInsets.symmetric(
        horizontal: responsive.wp(4),
        vertical: responsive.hp(2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: errorRed.withValues(alpha: 0.5)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: errorRed),
      ),
      hintText: "Enter OTP",
      hintStyle: TextStyle(
        fontFamily: RaidenTypography.fontFamilyFallback,
        fontSize: responsive.sp(14),
        color: grey5,
        letterSpacing: 0,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: grey7),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: raidenGold, width: 1.5),
      ),
    ),
  );
}
