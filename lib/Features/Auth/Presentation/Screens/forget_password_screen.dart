import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Core/Widgets/custom_text_form_field.dart';
import 'package:riden_user_app/Core/Widgets/form_validations.dart';

import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  TextEditingController textEditingForgetPasswordControllerEmail =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    final responsive = Responsive.of(context);

    return Scaffold(
      backgroundColor: sparkWhite,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFDF5),
              sparkWhite,
            ],
            stops: [0.0, 0.35],
          ),
        ),
        child: Stack(
          children: [
            // Subtle accent circle
            Positioned(
              top: -responsive.hp(5),
              left: -responsive.wp(15),
              child: Container(
                width: responsive.wp(50),
                height: responsive.wp(50),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      raidenGold.withValues(alpha: 0.08),
                      raidenGold.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            // Content
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.wp(6),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: responsive.hp(10)),

                        // Illustration
                        SizedBox(
                          height: responsive.hp(22),
                          child: SvgPicture.asset(
                            "assets/images/forgotpass.svg",
                          ),
                        ),
                        SizedBox(height: responsive.hp(3)),

                        // Title
                        Text(
                          "Reset Password".translate(context),
                          style: TextStyle(
                            fontFamily: RaidenTypography.fontFamilyFallback,
                            fontSize: responsive.sp(26),
                            fontWeight: FontWeight.w700,
                            color: raidenBlack,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: responsive.hp(1)),

                        // Description
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: responsive.wp(4)),
                          child: Text(
                            "Enter the email address associated with your account, and we'll email you a link to reset your password."
                                .translate(context),
                            style: TextStyle(
                              fontFamily: RaidenTypography.fontFamilyFallback,
                              fontSize: responsive.sp(14),
                              color: textSecondaryLight,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: responsive.hp(4)),

                        // Email field
                        TextFieldAdvance(
                          inputAlignment: TextAlign.start,
                          txt: "Email".translate(context),
                          icons: Icon(
                            Icons.mail_outline_rounded,
                            color: grey4,
                          ),
                          textEditingControllerCommon:
                              textEditingForgetPasswordControllerEmail,
                          inputType: TextInputType.emailAddress,
                          validator: (value) {
                            return validateEmail(value!, context);
                          },
                        ),
                        SizedBox(height: responsive.hp(5)),

                        // Send OTP button
                        SizedBox(
                          width: double.infinity,
                          height: responsive.hp(6.5),
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: raidenGold,
                              foregroundColor: raidenBlack,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              "Send Otp".translate(context),
                              style: TextStyle(
                                fontFamily:
                                    RaidenTypography.fontFamilyFallback,
                                fontSize: responsive.sp(16),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: responsive.hp(6)),

                        // Go back link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Try again".translate(context),
                              style: TextStyle(
                                fontFamily:
                                    RaidenTypography.fontFamilyFallback,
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
                                  fontFamily:
                                      RaidenTypography.fontFamilyFallback,
                                  fontSize: responsive.sp(14),
                                  fontWeight: FontWeight.w700,
                                  color: raidenBlack,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: responsive.hp(8)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
