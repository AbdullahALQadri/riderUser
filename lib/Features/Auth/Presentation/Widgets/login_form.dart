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

class LoginFormWidget extends StatefulWidget {
  final TextEditingController phoneController;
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

                    // Logo
                    commonlyUserLogo(
                      maxSize: responsive.authLogoSize,
                      minSize:
                          responsive.adaptive(mobile: 90.0, tablet: 110.0),
                    ),
                    SizedBox(height: responsive.hp(3)),

                    // Title
                    Text(
                      "Welcome Back".translate(context),
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: responsive.sp(26),
                        fontWeight: FontWeight.w700,
                        color: raidenBlack,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: responsive.hp(0.8)),
                    Text(
                      "Sign in to continue your journey".translate(context),
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: responsive.sp(14),
                        color: textSecondaryLight,
                      ),
                    ),
                    SizedBox(height: responsive.hp(4)),

                    // Phone field
                    _buildPhoneField(),
                    SizedBox(height: responsive.hp(3)),

                    // Sign in button
                    SizedBox(
                      width: double.infinity,
                      height: responsive.hp(6.5),
                      child: ElevatedButton(
                        onPressed: _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: raidenGold,
                          foregroundColor: raidenBlack,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          "Sign in".translate(context),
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
                    SizedBox(height: responsive.hp(3)),

                    // Social login
                    _buildSocialLoginButtons(),

                    const Spacer(flex: 1),

                    // Sign up link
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

  Widget _buildDivider() {
    final responsive = Responsive.of(context);

    return Row(
      children: [
        Expanded(child: Container(height: 1, color: grey7)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: responsive.wp(4)),
          child: Text(
            "or Sign in with".translate(context),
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

  Widget _buildSignUpRow() {
    final responsive = Responsive.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account?".translate(context),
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
              MaterialPageRoute(builder: (context) => const SignUp()),
            );
          },
          child: Text(
            "Sign Up".translate(context),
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

Widget loginForm({
  required GlobalKey<FormState> formKey,
  required BuildContext context,
  required TextEditingController phoneNumber,
}) {
  return LoginFormWidget(
    phoneController: phoneNumber,
    onNumericKeyboardChanged: (value) {
      isNumeric = value;
    },
  );
}
