import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Widgets/otp_text_field.dart';

Widget verifyOtpForm(
    {required BuildContext context,
    required GlobalKey<FormState> formKey,
    required TextEditingController otp,
    required int remainingTime,
    required bool isResendEnabled,
    required Function startResendTimer,
    required String whereOtpSend,
    required Function() verifyOtp,
    required Function()? resendOtp}) {
  final responsive = Responsive.of(context);

  return Form(
    key: formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: responsive.hp(10)),

        // OTP illustration
        SizedBox(
          height: responsive.hp(22),
          child: SvgPicture.asset("assets/images/otp_verfied_image.svg"),
        ),
        SizedBox(height: responsive.hp(3)),

        // Title
        Text(
          "Verification".translate(context),
          style: TextStyle(
            fontFamily: RaidenTypography.fontFamilyFallback,
            fontSize: responsive.sp(26),
            fontWeight: FontWeight.w700,
            color: raidenBlack,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: responsive.hp(1)),

        // Subtitle
        Text(
          "We have sent the code verification to".translate(context),
          style: TextStyle(
            fontFamily: RaidenTypography.fontFamilyFallback,
            fontSize: responsive.sp(14),
            color: textSecondaryLight,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: responsive.hp(0.5)),
        Text(
          whereOtpSend.translate(context),
          style: TextStyle(
            fontFamily: RaidenTypography.fontFamilyFallback,
            fontSize: responsive.sp(15),
            fontWeight: FontWeight.w600,
            color: raidenBlack,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: responsive.hp(3)),

        // OTP field
        otpTextField(context: context, otp: otp),
        SizedBox(height: responsive.hp(2.5)),

        // Resend section
        isResendEnabled
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive code?".translate(context),
                    style: TextStyle(
                      fontFamily: RaidenTypography.fontFamilyFallback,
                      fontSize: responsive.sp(14),
                      color: textSecondaryLight,
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: resendOtp,
                    child: Text(
                      "Resend Code".translate(context),
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: responsive.sp(14),
                        fontWeight: FontWeight.w700,
                        color: raidenBlack,
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Resend code in".translate(context),
                    style: TextStyle(
                      fontFamily: RaidenTypography.fontFamilyFallback,
                      fontSize: responsive.sp(14),
                      color: textSecondaryLight,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: raidenGold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '00:${remainingTime.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: responsive.sp(14),
                        fontWeight: FontWeight.w600,
                        color: raidenGold,
                      ),
                    ),
                  ),
                ],
              ),
        SizedBox(height: responsive.hp(6)),

        // Verify button
        SizedBox(
          width: double.infinity,
          height: responsive.hp(6.5),
          child: ElevatedButton(
            onPressed: verifyOtp,
            style: ElevatedButton.styleFrom(
              backgroundColor: raidenGold,
              foregroundColor: raidenBlack,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              "Verify".translate(context),
              style: TextStyle(
                fontFamily: RaidenTypography.fontFamilyFallback,
                fontSize: responsive.sp(16),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SizedBox(height: responsive.hp(4)),

        // Go back link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Try again".translate(context),
              style: TextStyle(
                fontFamily: RaidenTypography.fontFamilyFallback,
                fontSize: responsive.sp(14),
                color: textSecondaryLight,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Text(
                "Go Back".translate(context),
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: responsive.sp(14),
                  fontWeight: FontWeight.w700,
                  color: raidenGold,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
