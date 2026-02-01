import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:ride_on/core/extensions/workspace.dart';
import 'package:ride_on/core/utils/common_widget.dart';
import 'package:ride_on/core/utils/theme/project_color.dart';
import 'package:ride_on/core/utils/theme/theme_style.dart';
import 'package:ride_on/core/utils/translate.dart';
import 'package:ride_on/core/widgets/custom_text_form_field.dart';
import 'package:ride_on/features/auth/presentation/cubit/apple_login_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/google_login_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/login_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/user_authenticate_cubit.dart';
import 'package:ride_on/features/auth/presentation/screens/signup_screen.dart';
import 'package:ride_on/features/auth/presentation/widgets/login_with_other_button.dart';

Widget loginForm(
    {required GlobalKey<FormState> formKey,
    required BuildContext context,
    required TextEditingController phoneNumber}) {
  return Form(
    key: formKey,
    child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
      const SizedBox(height: 150),
      commonlyUserLogo(),
      const SizedBox(
        height: 10,
      ),
      Text("Sign in".translate(context), style: heading1(context)),
      Text("Welcome Back".translate(context),
          style:
              regular2(context).copyWith(color: notifires.getGrey3whiteColor)),
      const SizedBox(
        height: 20,
      ),
      const SizedBox(
        height: 20,
      ),
      BlocBuilder<SetCountryCubit, SetCountryState>(builder: (context, state) {
        return IntelPhoneFieldRefs(
          onTap: () {
            isNumeric = true;
          },
          onChanged: (value) {
            final countryCode = value?.countryISOCode ?? '';
            String number = value?.number ?? '';

            if (countryCode == 'MY' && number.startsWith('0')) {
              number = number.substring(1);
              phoneNumber.text = number;
              phoneNumber.selection = TextSelection.fromPosition(
                TextPosition(offset: number.length),
              );
            }
            return null;
          },
          key: ValueKey(state.countryCode),
          defultcountry: state.countryCode,
          textEditingControllerCommons: phoneNumber,
          oncountryChanged: (number) {
            context.read<SetCountryCubit>().reset();
            phoneNumber.clear();

            context.read<SetCountryCubit>().setCountry(
                dialCode: number.dialCode, countryCode: number.code);
          },
          hintText: "Phone no".translate(context),
          validator: (phoneNumber) {
            if (phoneNumber == null || phoneNumber.number.isEmpty) {
              return "Please enter your phone number".translate(context);
            }

            final countryCode = phoneNumber.countryISOCode;
            final expectedLength = phoneLengths[countryCode] ?? 10;

            String cleanedNumber =
                phoneNumber.number.replaceAll(RegExp(r'\D'), '');
            if (cleanedNumber.startsWith('0')) {
              cleanedNumber = cleanedNumber.substring(1);
            }

            if (cleanedNumber.length != expectedLength) {
              return "${"Phone number must be".translate(context)} $expectedLength ${"digits".translate(context)}";
            }

            return null;
          },
        );
      }),
      const SizedBox(
        height: 20,
      ),
      const SizedBox(height: 20),
      CustomsButtons(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              if (phoneNumber.text.isEmpty) {
                showErrorToastMessage(
                    "Please enter the phone number".translate(context));
                return;
              }
              context.read<AuthLoginCubit>().login(
                  context: context,
                  phoneCountry: context
                          .read<SetCountryCubit>()
                          .state
                          .dialCode
                          .startsWith("+")
                      ? context.read<SetCountryCubit>().state.dialCode
                      : "+${context.read<SetCountryCubit>().state.dialCode}",
                  phoneNumber: phoneNumber.text);
            }
          },
          textColor: blackColor,
          text: "Sign in",
          backgroundColor: themeColor),
      const SizedBox(
        height: 40,
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
              height: 2,
              width: MediaQuery.of(context).size.width * 0.08,
              color: notifires.getGrey4whiteColor),
          const SizedBox(width: 10),
          Text(
            "or Sign in with".translate(context),
            style: regular3(context),
          ),
          const SizedBox(width: 10),
          Container(
              height: 1.5,
              width: MediaQuery.of(context).size.width * 0.08,
              color: notifires.getGrey4whiteColor),
        ],
      ),
      const SizedBox(
        height: 30,
      ),
      Align(
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            loginWithOtherButton(
                icon: SvgPicture.asset("assets/images/google_icon.svg"),
                onTap: () {
                  context.read<GoogleLoginCubit>().googleLogin(context);
                }),
            if (Platform.isIOS) const SizedBox(width: 25),
            if (Platform.isIOS)
              loginWithOtherButton(
                  icon: SvgPicture.asset("assets/images/apple_icon.svg"),
                  onTap: () {
                    context.read<AppleLoginCubit>().appleLogin(context);
                  })
          ],
        ),
      ),
      const SizedBox(
        height: 50,
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Don't have an account?".translate(context),
            style:
                regular3(context).copyWith(color: notifires.getGrey2whiteColor),
          ),
          const SizedBox(width: 5),
          InkWell(
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const SignUp()));
            },
            child: Text(
              "Sign Up".translate(context),
              style: heading3Grey1(context).copyWith(
                color: blackColor,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 300)
    ]),
  );
}
