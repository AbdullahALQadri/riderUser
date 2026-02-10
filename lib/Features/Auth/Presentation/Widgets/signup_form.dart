import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Core/Mixins/form_mixin.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Core/Widgets/custom_text_form_field.dart';
import 'package:riden_user_app/Core/Widgets/form_validations.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/apple_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/google_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/signup_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/user_authenticate_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/login_screen.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Widgets/login_with_other_button.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Screens/static_screen.dart';

/// A StatefulWidget that renders the signup form with proper focus management.
///
/// Features:
/// - Proper FocusNode management for keyboard navigation
/// - Form validation
/// - Terms and conditions checkbox
/// - Integration with AuthSignUpCubit for signup functionality
/// - Social login buttons (Google, Apple)
class SignUpFormWidget extends StatefulWidget {
  /// Controller for the name input field.
  final TextEditingController nameController;

  /// Controller for the phone number input field.
  final TextEditingController phoneController;

  /// Controller for the email input field.
  final TextEditingController emailController;

  /// Callback when the numeric keyboard state changes (for iOS done button).
  final ValueChanged<bool>? onNumericKeyboardChanged;

  const SignUpFormWidget({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    this.onNumericKeyboardChanged,
  });

  @override
  State<SignUpFormWidget> createState() => _SignUpFormWidgetState();
}

class _SignUpFormWidgetState extends State<SignUpFormWidget> with FormMixin {
  late final GlobalKey<FormState> _formKey;
  late final FocusNode _nameFocusNode;
  late final FocusNode _emailFocusNode;
  bool _isChecked = false;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormState>();
    _nameFocusNode = createFocusNode();
    _emailFocusNode = createFocusNode();
  }

  void _handleSignUp() {
    if (_formKey.currentState!.validate()) {
      if (!_isChecked) {
        showErrorToastMessage(
            "Please select the terms and condition.".translate(context));
        return;
      }
      if (widget.phoneController.text.isEmpty) {
        showErrorToastMessage("Fill valid mobile number".translate(context));
        return;
      }

      final countryCubit = context.read<SetCountryCubit>();
      final dialCode = countryCubit.state.dialCode.startsWith("+")
          ? countryCubit.state.dialCode
          : "+${countryCubit.state.dialCode}";

      context.read<AuthSignUpCubit>().signUp(
            name: widget.nameController.text,
            phoneCountry: dialCode,
            defaultCountry: countryCubit.state.countryCode,
            phoneNumber: widget.phoneController.text,
            email: widget.emailController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: responsive.hp(12)),
          commonlyUserLogo(
            maxSize: responsive.authLogoSize,
            minSize: responsive.adaptive(mobile: 100.0, tablet: 120.0),
          ),
          SizedBox(height: responsive.hp(2)),
          Text("Get Started".translate(context), style: heading1(context)),
          Text(
            "Create an account to continue.".translate(context),
            style:
                regular2(context).copyWith(color: notifires.getGrey3whiteColor),
          ),
          SizedBox(height: responsive.hp(2.5)),
          _buildNameField(),
          SizedBox(height: responsive.hp(2.5)),
          _buildPhoneField(),
          SizedBox(height: responsive.hp(2.5)),
          _buildEmailField(),
          SizedBox(height: responsive.hp(2.5)),
          _buildTermsCheckbox(),
          SizedBox(height: responsive.hp(6)),
          _buildSignUpButton(),
          SizedBox(height: responsive.hp(5)),
          _buildDivider(),
          SizedBox(height: responsive.hp(2.5)),
          _buildSocialLoginButtons(),
          SizedBox(height: responsive.hp(6)),
          _buildSignInRow(),
          SizedBox(height: responsive.hp(30)),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return TextFieldAdvance(
      onTap: () {
        isNumeric = false;
        widget.onNumericKeyboardChanged?.call(false);
      },
      inputAlignment: TextAlign.start,
      txt: "Name".translate(context),
      textInputAction: TextInputAction.next,
      focusNode: _nameFocusNode,
      onFieldSubmitted: (_) {
        // Phone field will get focus automatically via FocusScope
        FocusScope.of(context).nextFocus();
      },
      icons: Icon(
        Icons.person_2_outlined,
        color: blackColor,
      ),
      textEditingControllerCommon: widget.nameController,
      inputType: TextInputType.name,
      validator: (value) {
        if (isValidName(value!)) {
          return null;
        } else {
          return "Please enter the name".translate(context);
        }
      },
    );
  }

  Widget _buildPhoneField() {
    return BlocBuilder<SetCountryCubit, SetCountryState>(
      builder: (context, state) {
        return IntelPhoneFieldRefs(
          onTap: () {
            isNumeric = true;
            widget.onNumericKeyboardChanged?.call(true);
          },
          key: ValueKey(state.countryCode),
          defultcountry: state.countryCode,
          textEditingControllerCommons: widget.phoneController,
          oncountryChanged: (number) {
            context.read<SetCountryCubit>().reset();
            widget.phoneController.clear();
            context.read<SetCountryCubit>().setCountry(
                  dialCode: number.dialCode,
                  countryCode: number.code,
                );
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
      },
    );
  }

  Widget _buildEmailField() {
    return TextFieldAdvance(
      onTap: () {
        isNumeric = false;
        widget.onNumericKeyboardChanged?.call(false);
      },
      inputAlignment: TextAlign.start,
      txt: "Email".translate(context),
      textInputAction: TextInputAction.done,
      focusNode: _emailFocusNode,
      onFieldSubmitted: (_) {
        _emailFocusNode.unfocus();
      },
      icons: Icon(
        Icons.mail_outline_outlined,
        color: blackColor,
      ),
      textEditingControllerCommon: widget.emailController,
      inputType: TextInputType.emailAddress,
      validator: (value) {
        return validateEmail(value!, context);
      },
    );
  }

  Widget _buildTermsCheckbox() {
    return Row(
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
              value: _isChecked,
              onChanged: (bool? newValue) {
                setState(() {
                  _isChecked = newValue ?? false;
                });
              },
              checkColor: whiteColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              ),
              side: BorderSide(
                color: notifires.getGrey3whiteColor,
                width: 2.0,
              ),
            ),
          ),
        ),
        const SizedBox(width: 5),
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
            child: Text.rich(
              TextSpan(
                text:
                    "${"By creating an account, you agree to our ".translate(context)}\n",
                style: regular3(context).copyWith(fontSize: 14),
                children: [
                  TextSpan(
                    text: "\n${"Terms and Condition".translate(context)}",
                    style: heading3Grey1(context).copyWith(
                      fontWeight: FontWeight.w200,
                      color: themeColor,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpButton() {
    return CustomsButtons(
      onPressed: _handleSignUp,
      textColor: blackColor,
      text: "Sign up",
      backgroundColor: themeColor,
    );
  }

  Widget _buildDivider() {
    final responsive = Responsive.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          height: 2,
          width: responsive.wp(8),
          color: notifires.getGrey4whiteColor,
        ),
        SizedBox(width: responsive.wp(2.5)),
        Text(
          "or Sign up with".translate(context),
          style: regular3(context),
        ),
        SizedBox(width: responsive.wp(2.5)),
        Container(
          height: 1.5,
          width: responsive.wp(8),
          color: notifires.getGrey4whiteColor,
        ),
      ],
    );
  }

  Widget _buildSocialLoginButtons() {
    final responsive = Responsive.of(context);

    return Align(
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          loginWithOtherButton(
            icon: SvgPicture.asset("assets/images/google_icon.svg"),
            onTap: () {
              context.read<GoogleLoginCubit>().googleLogin();
            },
          ),
          if (Platform.isIOS) SizedBox(width: responsive.wp(6)),
          if (Platform.isIOS)
            loginWithOtherButton(
              icon: SvgPicture.asset("assets/images/apple_icon.svg"),
              onTap: () {
                context.read<AppleLoginCubit>().appleLogin();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSignInRow() {
    return Row(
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
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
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
    );
  }
}

/// Legacy function wrapper for backward compatibility.
///
/// Use [SignUpFormWidget] instead for proper focus management.
Widget signUpForm({
  required GlobalKey<FormState> formKey,
  required BuildContext context,
  required bool isChecked,
  required bool isNumeric,
  required TextEditingController firstNmae,
  required TextEditingController phoneNumber,
  required TextEditingController email,
}) {
  // Return the new widget for backward compatibility
  return SignUpFormWidget(
    nameController: firstNmae,
    phoneController: phoneNumber,
    emailController: email,
    onNumericKeyboardChanged: (value) {
      // Legacy behavior - this doesn't actually update the caller's isNumeric
      // The caller should migrate to SignUpFormWidget
    },
  );
}
