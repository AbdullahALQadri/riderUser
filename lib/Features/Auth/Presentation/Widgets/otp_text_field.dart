import 'package:flutter/material.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

Widget otpTextField(
    {required BuildContext context,
    required TextEditingController otp,
    Function()? onTap}) {
  return TextFormField(
    onTap: onTap,
    style: regular3(context)
        .copyWith(fontSize: 20, color: notifires.getGrey2whiteColor),
    controller: otp,
    textAlign: TextAlign.center,
    keyboardType: TextInputType.number,
    onChanged: ((value) {}),
    decoration: InputDecoration(
      // prefixIcon: Icon(Icons.call_outlined),
      filled: true,
      fillColor: notifires.getBoxColor,
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        borderSide: BorderSide(color: notifires.getGrey6whiteColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        borderSide: BorderSide(color: notifires.getGrey6whiteColor),
      ),
      hintText: "Enter OTP",
      hintStyle: regular(context),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: notifires.getGrey6whiteColor)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: notifires.getGrey6whiteColor)),
    ),
  );
}
