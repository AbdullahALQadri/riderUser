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
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/apple_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/google_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/user_authenticate_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/signup_screen.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Widgets/login_with_other_button.dart';

/// A StatefulWidget that renders the login form with proper focus management.
///
/// Features:
/// - Proper FocusNode management for keyboard navigation
/// - Form validation
/// - Integration with AuthLoginCubit for login functionality
/// - Social login buttons (Google, Apple)
class LoginFormWidget extends StatefulWidget {
  /// Controller for the phone number input field.
  final TextEditingController phoneController;

  /// Callback when the numeric keyboard state changes (for iOS done button).
  final ValueChanged<bool>? onNumericKeyboardChanged;

  const LoginFormWidget({
    super.key,
    required this.phoneController,
    this.onNumericKeyboardChanged,
  });

  @override
  State<LoginFormWidget> createState() => _LoginFormWidgetState();
}

class _LoginFormWidgetState extends State<LoginFormWidget> with FormMixin {
  late final GlobalKey<FormState> _formKey;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormState>();
  }

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      if (widget.phoneController.text.isEmpty) {
        showErrorToastMessage(
            "Please enter the phone number".translate(context));
        return;
      }

      final countryCubit = context.read<SetCountryCubit>();
      final dialCode = countryCubit.state.dialCode.startsWith("+")
          ? countryCubit.state.dialCode
          : "+${countryCubit.state.dialCode}";

      context.read<AuthLoginCubit>().login(
            phoneCountry: dialCode,
            phoneNumber: widget.phoneController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);
    final isKeyboardVisible = context.isKeyboardVisible;

    return Form(
      key: _formKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: isKeyboardVisible
                ? const ClampingScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),
                    commonlyUserLogo(
                      maxSize: responsive.authLogoSize,
                      minSize:
                          responsive.adaptive(mobile: 100.0, tablet: 120.0),
                    ),
                    SizedBox(height: responsive.hp(2)),
                    Text("Sign in".translate(context),
                        style: heading1(context)),
                    SizedBox(height: responsive.hp(0.5)),
                    Text(
                      "Welcome Back".translate(context),
                      style: regular2(context)
                          .copyWith(color: notifires.getGrey3whiteColor),
                    ),
                    SizedBox(height: responsive.hp(4)),
                    _buildPhoneField(),
                    SizedBox(height: responsive.hp(3)),
                    _buildSignInButton(),
                    SizedBox(height: responsive.hp(4)),
                    _buildDivider(),
                    SizedBox(height: responsive.hp(3)),
                    _buildSocialLoginButtons(),
                    const Spacer(flex: 1),
                    _buildSignUpRow(),
                    SizedBox(height: responsive.hp(3)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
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
          onChanged: (value) {
            final countryCode = value?.countryISOCode ?? '';
            String number = value?.number ?? '';

            if (countryCode == 'MY' && number.startsWith('0')) {
              number = number.substring(1);
              widget.phoneController.text = number;
              widget.phoneController.selection = TextSelection.fromPosition(
                TextPosition(offset: number.length),
              );
            }
            return null;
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
      },
    );
  }

  Widget _buildSignInButton() {
    return CustomsButtons(
      onPressed: _handleLogin,
      textColor: blackColor,
      text: "Sign in",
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
          "or Sign in with".translate(context),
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

  Widget _buildSignUpRow() {
    return Row(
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
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SignUp()),
            );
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
    );
  }
}

/// Legacy function wrapper for backward compatibility.
///
/// Use [LoginFormWidget] instead for proper focus management.
Widget loginForm({
  required GlobalKey<FormState> formKey,
  required BuildContext context,
  required TextEditingController phoneNumber,
}) {
  // Return the new widget for backward compatibility
  return LoginFormWidget(
    phoneController: phoneNumber,
    onNumericKeyboardChanged: (value) {
      isNumeric = value;
    },
  );
}
