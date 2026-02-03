import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:ride_on/Core/Widgets/custom_text_form_field.dart';
import 'package:ride_on/Features/Auth/Presentation/Cubit/apple_login_cubit.dart';
import 'package:ride_on/Features/Auth/Presentation/Cubit/google_login_cubit.dart';
import 'package:ride_on/Features/Auth/Presentation/Cubit/login_cubit.dart';
import 'package:ride_on/Features/Auth/Presentation/Cubit/user_authenticate_cubit.dart';
import 'package:ride_on/Features/Auth/Presentation/Widgets/login_form.dart';
import 'package:ride_on/Features/Home/Presentation/Screens/item_home_screen.dart';
import 'package:ride_on/Features/Onboarding/Presentation/Screens/language_select_screen.dart';
import 'package:ride_on/Core/Extensions/workspace.dart';
import 'package:ride_on/Core/Utils/common_widget.dart';
import 'package:ride_on/Config/Themes/app_colors.dart';
import 'package:ride_on/Config/Themes/app_theme.dart';
import 'google_update_screen.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController textEditingLoginControllerPhoneNumber =
      TextEditingController();
  TextEditingController textEditingLoginControllerPassword =
      TextEditingController();

  bool isChecked = false;

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    textEditingLoginControllerPhoneNumber.dispose();
    textEditingLoginControllerPassword.dispose();
    super.dispose();
  }

  @override
  void initState() {
    context.read<SetCountryCubit>().reset();
    super.initState();
    isNumeric = false;
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return PopScope(
      canPop: false,
      child: Scaffold(
          bottomSheet: isNumeric == true && Platform.isIOS
              ? KeyboardDoneButton(
                  onTap: () {
                    setState(() {
                      isNumeric = false;
                    });
                  },
                )
              : null,
          resizeToAvoidBottomInset: false,
          backgroundColor: notifires.getbgcolor,
          body: MultiBlocListener(
              listeners: [
                BlocListener<AuthLoginCubit, AuthLoginState>(
                    listener: (context, state) {
                  if (state is LoginLoading) {
                    //بيعرض واجهة التحميل
                    Widgets.showLoader(context);
                  } else if (state is LoginSuccess) {
                    //اذا عمل تسجيل دخول ناجح رح ينتقل على واجهة ال verfy otp
                    Widgets.hideLoder(context);
                    context.read<AuthLoginCubit>().resetState();

                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => OtpScreen(
                                  number: textEditingLoginControllerPhoneNumber
                                      .text,
                                  countryCode:
                                      state.loginModel.data?.phoneCountry!,
                                  defaultCountry: defaultCountry,
                                  routeString: "Login",
                                  otpValue: state.loginModel.data!.resetToken!,
                                )));
                  } else if (state is LoginFailure) {
                    Widgets.hideLoder(context);
                    showErrorToastMessage(state.error);
                  }
                }),
                // هده اذا عمل تسجيل دخول ب استخدام google account
                BlocListener<GoogleLoginCubit, GoogleLoginState>(
                  listener: (context, state) {
                    if (state is GoogleLoginSucess) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const ItemHomeScreen()));
                    } else if (state is AddPhoneNumberState) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => GoogleUpdate(
                                    email: state.loginModel.data?.email ?? "",
                                  )));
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
                              builder: (context) => const ItemHomeScreen()));
                    } else if (state is AddPhoneNumberAppleState) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const GoogleUpdate()));
                    } else if (state is AppleLoginFailure) {
                      closeLoading();
                      showErrorToastMessage(state.error);
                    }
                  },
                )
              ],
              child: Stack(
                children: [
                  Positioned(
                      left: 0,
                      top: 0,
                      child: SvgPicture.asset(
                        "assets/images/EllipseTop.svg",
                      )),
                  SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Align(
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: Dimensions.containerWidth,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.paddingSizeLarge,
                          ),
                          child: loginForm(
                              formKey: _formKey,
                              context: context,
                              phoneNumber:
                                  textEditingLoginControllerPhoneNumber),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                      top: 70,
                      left: 10,
                      right: 10,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          languageButton(
                            onTap: () {
                              goTo(const SelectLanguageScreen(
                                isBack: true,
                              ));
                            },
                          ),
                        ],
                      )),
                ],
              ))),
    );
  }
}
