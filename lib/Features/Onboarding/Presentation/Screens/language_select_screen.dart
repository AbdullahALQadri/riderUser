import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Config/Routes/app_routes.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Core/Utils/responsive.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Cubit/localizations_cubit.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Screens/on_boarding_screen.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';

class SelectLanguageScreen extends StatefulWidget {
  final bool isBack;
  const SelectLanguageScreen({required this.isBack, super.key});

  @override
  State<SelectLanguageScreen> createState() => _SelectLanguageScreenState();
}

class _SelectLanguageScreenState extends State<SelectLanguageScreen>
    with SingleTickerProviderStateMixin {
  int _selectedValue = sl<StorageService>().getLanguage("lanValue") ?? -1;
  late AnimationController _animController;
  late Animation<double> _fadeIn;

  final List<Map<String, dynamic>> localeList = [
    {"name": "English", "locale": "en", "flag": "🇬🇧"},
    {"name": "العربية (Arabic)", "locale": "ar", "flag": "🇸🇦"},
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFDF5),
              Color(0xFFFFF8E1),
              sparkWhite,
            ],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeIn,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.wp(6),
                vertical: responsive.hp(2),
              ),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // Globe icon
                  Container(
                    width: responsive.wp(20),
                    height: responsive.wp(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: raidenGold.withValues(alpha: 0.1),
                    ),
                    child: Icon(
                      Icons.language_rounded,
                      size: responsive.wp(10),
                      color: raidenGold,
                    ),
                  ),

                  SizedBox(height: responsive.hp(3)),

                  Text(
                    "Choose Your Language".translate(context),
                    style: TextStyle(
                      fontFamily: RaidenTypography.fontFamilyFallback,
                      fontSize: responsive.sp(26),
                      fontWeight: FontWeight.w700,
                      color: raidenBlack,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: responsive.hp(1)),
                  Text(
                    "Select your preferred language to continue"
                        .translate(context),
                    style: TextStyle(
                      fontFamily: RaidenTypography.fontFamilyFallback,
                      fontSize: responsive.sp(14),
                      color: textSecondaryLight,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: responsive.hp(5)),

                  // Language Options
                  BlocBuilder<LanguageCubit, LanguageState>(
                    builder: (context, state) {
                      return Column(
                        children: List.generate(localeList.length, (index) {
                          final isSelected = _selectedValue == index;

                          return Padding(
                            padding:
                                EdgeInsets.only(bottom: responsive.hp(1.5)),
                            child: GestureDetector(
                              onTap: () => _selectLanguage(index),
                              child: AnimatedContainer(
                                duration: RaidenAnimations.normal,
                                curve: Curves.easeInOut,
                                padding: EdgeInsets.symmetric(
                                  horizontal: responsive.wp(5),
                                  vertical: responsive.hp(2),
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? raidenGold.withValues(alpha: 0.08)
                                      : sparkWhite,
                                  borderRadius: RaidenRadius.lgBorder,
                                  border: Border.all(
                                    color: isSelected ? raidenGold : grey7,
                                    width: isSelected ? 2 : 1,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: raidenGold
                                                .withValues(alpha: 0.12),
                                            blurRadius: 16,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : RaidenShadows.elevation1,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? raidenGold
                                                .withValues(alpha: 0.12)
                                            : grey9,
                                        borderRadius: RaidenRadius.mdBorder,
                                      ),
                                      child: Center(
                                        child: Text(
                                          localeList[index]['flag'],
                                          style: TextStyle(
                                              fontSize: responsive.sp(24)),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: responsive.wp(4)),
                                    Expanded(
                                      child: Text(
                                        localeList[index]['name'],
                                        style: TextStyle(
                                          fontFamily: RaidenTypography
                                              .fontFamilyFallback,
                                          fontSize: responsive.sp(16),
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                          color: raidenBlack,
                                        ),
                                      ),
                                    ),
                                    AnimatedContainer(
                                      duration: RaidenAnimations.fast,
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSelected
                                            ? raidenGold
                                            : Colors.transparent,
                                        border: Border.all(
                                          color:
                                              isSelected ? raidenGold : grey5,
                                          width: 2,
                                        ),
                                      ),
                                      child: isSelected
                                          ? const Icon(Icons.check,
                                              size: 14, color: sparkWhite)
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),

                  const Spacer(flex: 3),

                  // Continue button
                  SizedBox(
                    width: double.infinity,
                    height: responsive.hp(6.5),
                    child: AnimatedOpacity(
                      duration: RaidenAnimations.normal,
                      opacity: _selectedValue != -1 ? 1.0 : 0.5,
                      child: ElevatedButton(
                        onPressed: _selectedValue != -1
                            ? () {
                                if (widget.isBack) {
                                  goBack();
                                } else {
                                  goToWithClear(const Onboardingscreen());
                                }
                              }
                            : null,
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
                            fontSize: responsive.sp(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: responsive.hp(4)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _selectLanguage(int index) {
    context.read<LanguageCubit>().changeLanguage(localeList[index]["locale"]);

    sl<StorageService>().putLanguage('lCode', localeList[index]['locale']);
    sl<StorageService>().putLanguage("lanValue", index);
    setState(() {
      _selectedValue = index;
    });
    context.read<LCodeCubit>().changeLanguage(localeList[index]['locale']);
  }
}
