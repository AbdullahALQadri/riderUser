import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/apple_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/google_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/google_update_screen.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/login_screen.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/signup_screen.dart';
import 'package:riden_user_app/Features/Home/Presentation/Screens/item_home_screen.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Screens/language_select_screen.dart';
import '../widgets/onboarding_hero_section.dart';
import '../widgets/social_login_buttons.dart';

class Onboardingscreen extends StatefulWidget {
  const Onboardingscreen({super.key});

  @override
  State<Onboardingscreen> createState() => _OnboardingscreenState();
}

class _OnboardingscreenState extends State<Onboardingscreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    final responsive = Responsive.of(context);

    return Scaffold(
      backgroundColor: sparkWhite,
      body: MultiBlocListener(
        listeners: [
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
            SingleChildScrollView(
              child: Column(
                children: [
                  const OnboardingHeroSection(),

                  // Bottom action section with animation
                  FadeTransition(
                    opacity: _fadeIn,
                    child: SlideTransition(
                      position: _slideUp,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            // Primary CTA
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => const SignUp()),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: raidenGold,
                                  foregroundColor: raidenBlack,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  "Get Started".translate(context),
                                  style: TextStyle(
                                    fontFamily:
                                        RaidenTypography.fontFamilyFallback,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            const SocialLoginButtons(),

                            const SizedBox(height: 24),

                            // Sign in link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Already have an account?"
                                      .translate(context),
                                  style: TextStyle(
                                    fontFamily:
                                        RaidenTypography.fontFamilyFallback,
                                    fontSize: 14,
                                    color: textSecondaryLight,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const LoginScreen(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    "Sign in".translate(context),
                                    style: TextStyle(
                                      fontFamily:
                                          RaidenTypography.fontFamilyFallback,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: raidenBlack,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Language button - top right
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
                        goTo(const SelectLanguageScreen(isBack: true));
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
