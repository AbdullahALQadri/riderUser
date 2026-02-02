import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:ride_on/core/utils/common_widget.dart';
import 'package:ride_on/core/utils/theme/project_color.dart';
import 'package:ride_on/core/utils/theme/theme_style.dart';
import 'package:ride_on/core/utils/translate.dart';
import 'package:ride_on/features/auth/presentation/widgets/otp_text_field.dart';

Widget verifyOtpForm(
    {required BuildContext context,
    required GlobalKey<FormState> formKey,
    required TextEditingController otp,
    required int remainingTime,
    required bool isResendEnabled,
    required Function startResendTimer,
    required String whereOtpSend,
    required Function() verifyOtp,
    required Function()? resendOtp
    }) {
  return Form(
    key: formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(
          height: 80,
        ),
        SizedBox(
          height: 220,
          child: SvgPicture.asset("assets/images/otp_verfied_image.svg"),
        ),
        const SizedBox(
          height: 20,
        ),
        Text("Verification".translate(context),
            style: heading1Grey1(context)
                .copyWith(color: notifires.getGrey2whiteColor)),
        const SizedBox(
          height: 10,
        ),
        Text("We have sent the code verification to".translate(context),
            style: regular2(context)),
        const SizedBox(height: 10),
        Text(whereOtpSend.translate(context),
            style: regular2(context).copyWith(fontSize: 18)),
        const SizedBox(height: 20),
        otpTextField(context: context, otp: otp),
        const SizedBox(
          height: 20,
        ),
        isResendEnabled
            ? SizedBox(
                height: 22,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Didn't receive code?".translate(context),
                        style: regular3(context)
                            .copyWith(color: notifires.getGrey2whiteColor)),
                    const SizedBox(width: 5),
                    InkWell(
                      onTap:resendOtp,
                      child: Text("Resend Code".translate(context),
                          style: regular2(context)
                              .copyWith(color: Colors.black, fontSize: 16)),
                    ),
                  ],
                ),
              )
            : SizedBox(
                height: 22,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Resend code in".translate(context),
                      style: regular3(context)
                          .copyWith(color: notifires.getGrey2whiteColor),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Text('00:$remainingTime',
                        style: regular2(context).copyWith(
                          color: themeColor,
                          fontSize: 16,
                        ))
                  ],
                ),
              ),
        const SizedBox(
          height: 80,
        ),
        CustomsButtons(
            onPressed: verifyOtp,
            text: "Verify".translate(context),
            textColor: blackColor,
            backgroundColor: themeColor),
        const SizedBox(
          height: 60,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Try again".translate(context),
              style: regular3(context)
                  .copyWith(color: notifires.getGrey2whiteColor),
            ),
            const SizedBox(
              width: 8,
            ),
            InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Text(
                  "Go Back".translate(context),
                  style: boldstyle(context).copyWith(color: themeColor),
                )),
          ],
        ),
      ],
    ),
  );
}
