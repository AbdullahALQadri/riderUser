import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:ride_on/core/utils/common_widget.dart';
import 'package:ride_on/core/utils/theme/project_color.dart';
import 'package:ride_on/core/utils/theme/theme_style.dart';
import 'package:ride_on/core/utils/translate.dart';
import 'package:ride_on/core/widgets/custom_text_form_field.dart';
import 'package:ride_on/core/widgets/form_validations.dart';
import 'package:ride_on/features/auth/presentation/cubit/apple_login_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/google_login_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/signup_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/user_authenticate_cubit.dart';
import 'package:ride_on/features/auth/presentation/screens/login_screen.dart';
import 'package:ride_on/features/auth/presentation/widgets/login_with_other_button.dart';
import 'package:ride_on/features/profile/presentation/screens/static_screen.dart';

Widget signUpForm(
    {required GlobalKey<FormState> formKey,
    required BuildContext context,
    required bool isChecked,
    required bool isNumeric,
    required TextEditingController firstNmae,
    required TextEditingController phoneNumber,
    required TextEditingController email}) {
  return Form(
    key: formKey,
    child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
      const SizedBox(height: 130),
      commonlyUserLogo(),
      const SizedBox(
        height: 10,
      ),
      Text("Get Started".translate(context), style: heading1(context)),
      Text("Create an account to continue.".translate(context),
          style:
              regular2(context).copyWith(color: notifires.getGrey3whiteColor)),
      const SizedBox(
        height: 20,
      ),
      TextFieldAdvance(
        onTap: () {
          isNumeric = false;
        },
        inputAlignment: TextAlign.start,
        txt: "Name".translate(context),
        textInputAction: TextInputAction.next,
        onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
        icons: Icon(
          Icons.person_2_outlined,
          color: blackColor,
        ),
        textEditingControllerCommon: firstNmae,
        inputType: TextInputType.name,
        validator: (value) {
          if (isValidName(value!)) {
            return null;
          } else {
            return "Please enter the name".translate(context);
          }
        },
      ),
      const SizedBox(
        height: 20,
      ),
      BlocBuilder<SetCountryCubit, SetCountryState>(builder: (context, state) {
        return IntelPhoneFieldRefs(
          onTap: () {
            isNumeric = true;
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
          validator: (phoneNumber) {
            if (phoneNumber == null || phoneNumber.number.isEmpty) {
              return "Please enter your phone number".translate(context);
            }
            int expectedLength = phoneLengths[phoneNumber.countryISOCode] ?? 10;
            if (phoneNumber.number.length != expectedLength) {
              return "${"Phone number must be".translate(context)} $expectedLength ${"digits".translate(context)}";
            }
            return null;
          },
        );
      }),
      const SizedBox(
        height: 20,
      ),
      TextFieldAdvance(
        onTap: () {
          isNumeric = false;
        },
        inputAlignment: TextAlign.start,
        txt: "Email".translate(context),
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => FocusScope.of(context).unfocus(),
        icons: Icon(
          Icons.mail_outline_outlined,
          color: blackColor,
        ),
        textEditingControllerCommon: email,
        inputType: TextInputType.emailAddress,
        validator: (value) {
          return validateEmail(value!, context);
        },
      ),
      const SizedBox(height: 20),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints.expand(width: 33, height: 40),
            color: Colors.transparent,
            padding: const EdgeInsets.only(right: 5),
            child: Transform.scale(
              scale: 1.2,
              child: Checkbox(
                activeColor: themeColor,
                focusColor: whiteColor,
                value: isChecked,
                onChanged: (bool? newValue) {
                  isChecked = newValue!;
                },
                checkColor: whiteColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                ),
                side:
                    BorderSide(color: notifires.getGrey3whiteColor, width: 2.0),
              ),
            ),
          ),
          const SizedBox(
            width: 5,
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  useRootNavigator: true,
                  backgroundColor: notifires.getbgcolor,
                  isScrollControlled: true,
                  useSafeArea: true,
                  context: context,
                  builder: (BuildContext context) {
                    return const StaticScreen(data: "Terms and Conditions");
                  },
                );
              },
              child: Text.rich(TextSpan(
                  text: "By creating an account, you agree to our "
                          .translate(context) +
                      "\n".translate(context),
                  style: regular3(context).copyWith(fontSize: 14),
                  children: [
                    TextSpan(
                        text: "\n${"Terms and Condition".translate(context)}",
                        style: heading3Grey1(context).copyWith(
                            fontWeight: FontWeight.w200,
                            color: themeColor,
                            fontSize: 14))
                  ])),
            ),
          )
        ],
      ),
      const SizedBox(height: 50),
      CustomsButtons(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              if (isChecked == false) {
                showErrorToastMessage("Please select the terms and condition."
                    .translate(context));
                return;
              }
              if (phoneNumber.text.isEmpty) {
                showErrorToastMessage(
                    "Fill valid mobile number".translate(context));
                return;
              }
              context.read<AuthSignUpCubit>().signUp(
                    name: firstNmae.text,
                    phoneCountry: context
                            .read<SetCountryCubit>()
                            .state
                            .dialCode
                            .startsWith("+")
                        ? context.read<SetCountryCubit>().state.dialCode
                        : "+${context.read<SetCountryCubit>().state.dialCode}",
                    defaultCountry:
                        context.read<SetCountryCubit>().state.countryCode,
                    phoneNumber: phoneNumber.text,
                    email: email.text,
                  );
            }
          },
          textColor: blackColor,
          text: "Sign up",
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
            "or Sign up with".translate(context),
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
        height: 20,
      ),
      Align(
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            loginWithOtherButton(
                icon: SvgPicture.asset("assets/images/google_icon.svg"),
                onTap: () {
                  context.read<GoogleLoginCubit>().googleLogin();
                }),
            if (Platform.isIOS) const SizedBox(width: 25),
            if (Platform.isIOS)
              loginWithOtherButton(
                  icon: SvgPicture.asset("assets/images/apple_icon.svg"),
                  onTap: () {
                    context.read<AppleLoginCubit>().appleLogin();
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
            "Already have an account?".translate(context),
            style:
                regular3(context).copyWith(color: notifires.getGrey2whiteColor),
          ),
          const SizedBox(width: 5),
          InkWell(
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()));
            },
            child: Text(
              "Sign in".translate(context),
              style: heading1(context).copyWith(
                color: blackColor,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 250),
    ]),
  );
}
