import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Core/Widgets/custom_text_form_field.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/signup_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/user_authenticate_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Widgets/login_form.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Widgets/signup_form.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Screens/language_select_screen.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'otp_screen.dart';

class AuthTabsScreen extends StatefulWidget {
  final int initialTabIndex;

  const AuthTabsScreen({super.key, this.initialTabIndex = 0});

  @override
  State<AuthTabsScreen> createState() => _AuthTabsScreenState();
}

class _AuthTabsScreenState extends State<AuthTabsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Login controllers
  final TextEditingController _loginPhoneController = TextEditingController();

  // SignUp controllers
  final TextEditingController _signUpNameController = TextEditingController();
  final TextEditingController _signUpEmailController = TextEditingController();
  final TextEditingController _signUpPhoneController = TextEditingController();
  final TextEditingController _signUpPasswordController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    context.read<SetCountryCubit>().reset();
    isNumeric = false;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginPhoneController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPhoneController.dispose();
    _signUpPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    final r = Responsive.of(context);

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
        backgroundColor: sparkWhite,
        body: MultiBlocListener(
          listeners: [
            // Login BlocListener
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
                        number: _loginPhoneController.text,
                        countryCode: state.loginModel.data?.phoneCountry!,
                        defaultCountry: defaultCountry,
                        routeString: "Login",
                        otpValue: state.loginModel.data!.resetToken!,
                      ),
                    ),
                  );
                } else if (state is LoginFailure) {
                  Widgets.hideLoder(context);
                  showErrorToastMessage(state.error);
                }
              },
            ),
            // SignUp BlocListener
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
          ],
          child: SafeArea(
            child: Column(
              children: [
                // Top bar with language button
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.wp(5),
                    vertical: r.hp(0.5),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: languageButton(
                      onTap: () {
                        goTo(const SelectLanguageScreen(isBack: true));
                      },
                    ),
                  ),
                ),

                // Logo (single instance)
                commonlyUserLogo(
                  maxSize: r.authLogoSize,
                  minSize: r.authLogoSize * 0.75,
                ),
                SizedBox(height: r.hp(2)),

                // TabBar inside a Card
                Card(
                  margin: EdgeInsets.symmetric(horizontal: r.wp(6)),
                  elevation: 2,
                  shadowColor: Colors.black.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(r.radiusMedium),
                  ),
                  color: grey8.withValues(alpha: 0.5),
                  surfaceTintColor: Colors.transparent,
                  clipBehavior: Clip.antiAlias,
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: raidenGold,
                      borderRadius:
                          BorderRadius.circular(r.radiusMedium * 0.85),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelColor: raidenBlack,
                    unselectedLabelColor: textSecondaryLight,
                    labelStyle: TextStyle(
                      fontFamily: RaidenTypography.fontFamilyFallback,
                      fontSize: r.sp(15),
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontFamily: RaidenTypography.fontFamilyFallback,
                      fontSize: r.sp(15),
                      fontWeight: FontWeight.w500,
                    ),
                    labelPadding: EdgeInsets.zero,
                    padding: EdgeInsets.all(r.wp(1)),
                    onTap: (_) {
                      // Reset country cubit when switching tabs
                      context.read<SetCountryCubit>().reset();
                    },
                    tabs: [
                      Tab(text: "Login".translate(context)),
                      Tab(text: "Register".translate(context)),
                    ],
                  ),
                ),

                // TabBarView
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Tab 1: Login
                      Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: r.wp(6)),
                        child: LoginFormWidget(
                          phoneController: _loginPhoneController,
                          onNumericKeyboardChanged: (value) {
                            setState(() {
                              isNumeric = value;
                            });
                          },
                        ),
                      ),
                      // Tab 2: Register
                      SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.viewInsetsOf(context).bottom,
                        ),
                        child: Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: r.wp(6)),
                          child: SignUpFormWidget(
                            nameController: _signUpNameController,
                            phoneController: _signUpPhoneController,
                            emailController: _signUpEmailController,
                            onNumericKeyboardChanged: (value) {
                              setState(() {
                                isNumeric = value;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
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
