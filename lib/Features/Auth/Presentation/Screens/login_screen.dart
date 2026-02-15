import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/Core/Widgets/custom_text_form_field.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/apple_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/google_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/user_authenticate_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Widgets/login_form.dart';
import 'package:riden_user_app/Features/Home/Presentation/Screens/item_home_screen.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Screens/language_select_screen.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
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

  bool isChecked = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    textEditingLoginControllerPhoneNumber.dispose();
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
    final responsive = Responsive.of(context);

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
        resizeToAvoidBottomInset: true,
        backgroundColor: sparkWhite,
        body: MultiBlocListener(
          listeners: [
            BlocListener<AuthLoginCubit, AuthLoginState>(
                listener: (context, state) {
              if (state is LoginLoading) {
                Widgets.showLoader(context);
              } else if (state is LoginSuccess) {
                Widgets.hideLoder(context);
                context.read<AuthLoginCubit>().resetState();

                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => OtpScreen(
                              number:
                                  textEditingLoginControllerPhoneNumber.text,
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
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFFDF5),
                  sparkWhite,
                ],
                stops: [0.0, 0.4],
              ),
            ),
            child: Stack(
              children: [
                // Subtle gold accent circle top-left
                Positioned(
                  top: -responsive.hp(5),
                  left: -responsive.wp(15),
                  child: Container(
                    width: responsive.wp(50),
                    height: responsive.wp(50),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          raidenGold.withValues(alpha: 0.08),
                          raidenGold.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),

                SafeArea(
                  child: SizedBox.expand(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: responsive.wp(6),
                      ),
                      child: loginForm(
                        formKey: _formKey,
                        context: context,
                        phoneNumber:
                            textEditingLoginControllerPhoneNumber,
                      ),
                    ),
                  ),
                ),

                // Language button
                Positioned(
                  top: responsive.hp(6),
                  left: responsive.wp(4),
                  right: responsive.wp(4),
                  child: SafeArea(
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
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
