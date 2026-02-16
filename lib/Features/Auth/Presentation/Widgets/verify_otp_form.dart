import 'package:flutter/material.dart';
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
  return Form(
    key: formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 80),

        // Lock icon
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: raidenGold.withValues(alpha: 0.1),
          ),
          child: const Icon(
            Icons.lock_outline_rounded,
            size: 32,
            color: raidenGold,
          ),
        ),
        const SizedBox(height: 24),

        // Title
        Text(
          "Verify your number".translate(context),
          style: TextStyle(
            fontFamily: RaidenTypography.fontFamilyFallback,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: raidenBlack,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 8),

        // Subtitle
        Text(
          "We have sent the code verification to".translate(context),
          style: TextStyle(
            fontFamily: RaidenTypography.fontFamilyFallback,
            fontSize: 14,
            color: textSecondaryLight,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          whereOtpSend.translate(context),
          style: TextStyle(
            fontFamily: RaidenTypography.fontFamilyFallback,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: raidenBlack,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),

        // OTP field
        otpTextField(context: context, otp: otp),
        const SizedBox(height: 20),

        // Resend section
        isResendEnabled
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive code?".translate(context),
                    style: TextStyle(
                      fontFamily: RaidenTypography.fontFamilyFallback,
                      fontSize: 14,
                      color: textSecondaryLight,
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: resendOtp,
                    child: Text(
                      "Resend".translate(context),
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: raidenGold,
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
                      fontSize: 14,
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
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: raidenGold,
                      ),
                    ),
                  ),
                ],
              ),
        const SizedBox(height: 48),

        // Verify button
        SizedBox(
          width: double.infinity,
          height: 56,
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
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),

        // Change number link
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Text(
            "Change number".translate(context),
            style: TextStyle(
              fontFamily: RaidenTypography.fontFamilyFallback,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: raidenGold,
            ),
          ),
        ),
      ],
    ),
  );
}
