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

class SignUpFormWidget extends StatefulWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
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

          // Logo
          commonlyUserLogo(
            maxSize: responsive.authLogoSize,
            minSize: responsive.adaptive(mobile: 90.0, tablet: 110.0),
          ),
          SizedBox(height: responsive.hp(2.5)),

          // Title
          Text(
            "Create Account".translate(context),
            style: TextStyle(
              fontFamily: RaidenTypography.fontFamilyFallback,
              fontSize: responsive.sp(26),
              fontWeight: FontWeight.w700,
              color: raidenBlack,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: responsive.hp(0.5)),
          Text(
            "Sign up to start your journey".translate(context),
            style: TextStyle(
              fontFamily: RaidenTypography.fontFamilyFallback,
              fontSize: responsive.sp(14),
              color: textSecondaryLight,
            ),
          ),
          SizedBox(height: responsive.hp(3)),

          // Name field
          _buildNameField(),
          SizedBox(height: responsive.hp(2)),

          // Phone field
          _buildPhoneField(),
          SizedBox(height: responsive.hp(2)),

          // Email field
          _buildEmailField(),
          SizedBox(height: responsive.hp(2)),

          // Terms checkbox
          _buildTermsCheckbox(),
          SizedBox(height: responsive.hp(4)),

          // Sign up button
          SizedBox(
            width: double.infinity,
            height: responsive.hp(6.5),
            child: ElevatedButton(
              onPressed: _handleSignUp,
              style: ElevatedButton.styleFrom(
                backgroundColor: raidenGold,
                foregroundColor: raidenBlack,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                "Sign up".translate(context),
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: responsive.sp(16),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(height: responsive.hp(4)),

          // Divider
          _buildDivider(),
          SizedBox(height: responsive.hp(2.5)),

          // Social login
          _buildSocialLoginButtons(),
          SizedBox(height: responsive.hp(4)),

          // Sign in link
          _buildSignInRow(),
          SizedBox(height: responsive.hp(6)),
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
        FocusScope.of(context).nextFocus();
      },
      icons: Icon(
        Icons.person_outline_rounded,
        color: grey4,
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
        Icons.mail_outline_rounded,
        color: grey4,
      ),
      textEditingControllerCommon: widget.emailController,
      inputType: TextInputType.emailAddress,
      validator: (value) {
        return validateEmail(value!, context);
      },
    );
  }

  Widget _buildTermsCheckbox() {
    final responsive = Responsive.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            activeColor: raidenGold,
            value: _isChecked,
            onChanged: (bool? newValue) {
              setState(() {
                _isChecked = newValue ?? false;
              });
            },
            checkColor: raidenBlack,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            side: BorderSide(
              color: grey5,
              width: 1.5,
            ),
          ),
        ),
        const SizedBox(width: 10),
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
                text: "By creating an account, you agree to our "
                    .translate(context),
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: responsive.sp(13),
                  color: textSecondaryLight,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: "Terms and Condition".translate(context),
                    style: TextStyle(
                      fontFamily: RaidenTypography.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      color: raidenGold,
                      fontSize: responsive.sp(13),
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

  Widget _buildDivider() {
    final responsive = Responsive.of(context);

    return Row(
      children: [
        Expanded(child: Container(height: 1, color: grey7)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: responsive.wp(4)),
          child: Text(
            "or Sign up with".translate(context),
            style: TextStyle(
              fontFamily: RaidenTypography.fontFamilyFallback,
              fontSize: responsive.sp(13),
              color: textSecondaryLight,
            ),
          ),
        ),
        Expanded(child: Container(height: 1, color: grey7)),
      ],
    );
  }

  Widget _buildSocialLoginButtons() {
    final responsive = Responsive.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        loginWithOtherButton(
          icon: SvgPicture.asset("assets/images/google_icon.svg",
              width: 22, height: 22),
          onTap: () {
            context.read<GoogleLoginCubit>().googleLogin();
          },
        ),
        if (Platform.isIOS) SizedBox(width: responsive.wp(4)),
        if (Platform.isIOS)
          loginWithOtherButton(
            icon: SvgPicture.asset("assets/images/apple_icon.svg",
                width: 22, height: 22),
            onTap: () {
              context.read<AppleLoginCubit>().appleLogin();
            },
          ),
      ],
    );
  }

  Widget _buildSignInRow() {
    final responsive = Responsive.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Already have an account?".translate(context),
          style: TextStyle(
            fontFamily: RaidenTypography.fontFamilyFallback,
            fontSize: responsive.sp(14),
            color: textSecondaryLight,
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          },
          child: Text(
            "Sign in".translate(context),
            style: TextStyle(
              fontFamily: RaidenTypography.fontFamilyFallback,
              fontSize: responsive.sp(14),
              fontWeight: FontWeight.w700,
              color: raidenBlack,
            ),
          ),
        ),
      ],
    );
  }
}

Widget signUpForm({
  required GlobalKey<FormState> formKey,
  required BuildContext context,
  required bool isChecked,
  required bool isNumeric,
  required TextEditingController firstNmae,
  required TextEditingController phoneNumber,
  required TextEditingController email,
}) {
  return SignUpFormWidget(
    nameController: firstNmae,
    phoneController: phoneNumber,
    emailController: email,
    onNumericKeyboardChanged: (value) {},
  );
}
