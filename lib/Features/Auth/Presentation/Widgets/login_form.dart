import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Core/Mixins/form_mixin.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Core/Widgets/custom_text_form_field.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/user_authenticate_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/signup_screen.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Widgets/social_login_buttons.dart';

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
                      maxSize: 120,
                      minSize: 90,
                    ),
                    const SizedBox(height: 24),

                    // Title
                    Text(
                      "Welcome Back".translate(context),
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: raidenBlack,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Enter your phone number to continue"
                          .translate(context),
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: 14,
                        color: textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Phone field
                    _buildPhoneField(),
                    const SizedBox(height: 24),

                    // Continue button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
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
                          "Continue".translate(context),
                          style: TextStyle(
                            fontFamily: RaidenTypography.fontFamilyFallback,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Social login (shared widget with divider)
                    const SocialLoginButtons(),

                    const Spacer(flex: 1),

                    // Sign up link
                    _buildSignUpRow(),
                    const SizedBox(height: 24),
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

  Widget _buildSignUpRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account?".translate(context),
          style: TextStyle(
            fontFamily: RaidenTypography.fontFamilyFallback,
            fontSize: 14,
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
              fontSize: 14,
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
