import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

import 'package:riden_user_app/Core/Widgets/custom_text_form_field.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/apple_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/google_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/signup_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/user_authenticate_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Widgets/signup_form.dart';
import 'package:riden_user_app/Features/Home/Presentation/Screens/item_home_screen.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Screens/language_select_screen.dart';

import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';

import 'google_update_screen.dart';
import 'otp_screen.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final TextEditingController textEditingSignUpControllerFirstName =
      TextEditingController();
  final TextEditingController textEditingSignUpControllerEmail =
      TextEditingController();
  final TextEditingController textEditingSingUpControllerlastName =
      TextEditingController();
  final TextEditingController textEditingSingUpControllerPhoneNumber =
      TextEditingController();
  final TextEditingController textEditingSignUpControllerPassword =
      TextEditingController();

  bool isChecked = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    context.read<SetCountryCubit>().reset();
    super.initState();
    isNumeric = false;
  }

  @override
  void dispose() {
    textEditingSignUpControllerFirstName.dispose();
    textEditingSignUpControllerEmail.dispose();
    textEditingSingUpControllerlastName.dispose();
    textEditingSingUpControllerPhoneNumber.dispose();
    textEditingSignUpControllerPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);

    return PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        bottomSheet: isNumeric == true && Platform.isIOS
            ? KeyboardDoneButton(
                onTap: () {
                  setState(() {
                    isNumeric = false;
                  });
                },
              )
            : null,
        backgroundColor: notifires.getbgcolor,
        body: MultiBlocListener(
          listeners: [
            BlocListener<AuthSignUpCubit, AuthSignUpState>(
              listener: (context, state) {
                if (state is SignUpLoading) {
                  Widgets.showLoader(context);
                } else if (state is SignUpSuccess) {
                  Widgets.hideLoder(context);
                  context.read<AuthSignUpCubit>().resetState();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OtpScreen(
                        number: state.loginModel.data!.phone,
                        countryCode: state.loginModel.data!.phoneCountry,
                        otpValue: state.loginModel.data!.otpValue,
                        email: "",
                        defaultCountry: state.loginModel.data!.defaultCountry,
                        changeMobile: false,
                        loginWithSocialMedia: false,
                        routeString: "SignUp",
                      ),
                    ),
                  );
                } else if (state is SignUpFailure) {
                  Widgets.hideLoder(context);
                  showErrorToastMessage(state.error);
                }
              },
            ),
            BlocListener<GoogleLoginCubit, GoogleLoginState>(
              listener: (context, state) {
                if (state is GoogleLoginSucess) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ItemHomeScreen(),
                    ),
                  );
                } else if (state is AddPhoneNumberState) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GoogleUpdate(
                        email: state.loginModel.data?.email ?? "",
                      ),
                    ),
                  );
                } else if (state is GoogleLoginFailure) {
                  showErrorToastMessage(state.error);
                }
              },
            ),
            BlocListener<AppleLoginCubit, AppleLoginState>(
              listener: (context, state) {
                if (state is AppleLoginSuccess) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ItemHomeScreen(),
                    ),
                  );
                } else if (state is AddPhoneNumberAppleState) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GoogleUpdate(),
                    ),
                  );
                } else if (state is AppleLoginFailure) {
                  closeLoading();
                  showErrorToastMessage(state.error);
                }
              },
            ),
          ],
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        child: SvgPicture.asset(
                          "assets/images/EllipseTop.svg",
                        ),
                      ),
                      Positioned(
                        top: Responsive.of(context).hp(8),
                        left: Responsive.of(context).wp(2.5),
                        right: Responsive.of(context).wp(2.5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            languageButton(
                              onTap: () {
                                goTo(const SelectLanguageScreen(isBack: true));
                              },
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal:
                                Responsive.of(context).horizontalPadding,
                          ),
                          child: signUpForm(
                            formKey: _formKey,
                            context: context,
                            isChecked: isChecked,
                            isNumeric: isNumeric,
                            firstNmae: textEditingSignUpControllerFirstName,
                            phoneNumber: textEditingSingUpControllerPhoneNumber,
                            email: textEditingSignUpControllerEmail,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
