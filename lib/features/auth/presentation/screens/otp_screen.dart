import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ride_on/app/route_settings.dart';
import 'package:ride_on/core/widgets/custom_text_form_field.dart';
import 'package:ride_on/features/auth/presentation/cubit/otp_verify_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/resend_otp_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/user_authenticate_cubit.dart';
import 'package:ride_on/features/auth/presentation/widgets/verify_otp_form.dart';
import 'package:ride_on/features/home/presentation/cubit/item_home_screen.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widget.dart';
import '../../../../core/utils/theme/project_color.dart';
import '../../../../core/utils/theme/theme_style.dart';

class OtpScreen extends StatefulWidget {
  final String? number;
  final String? countryCode;
  final String? otpValue;
  final String? email;
  final bool? changeMobile;
  final bool? changeEmail;
  final String? defaultCountry;
  final String? routeString;
  final bool? loginWithSocialMedia;

  const OtpScreen(
      {super.key,
      this.number,
      this.routeString,
      this.countryCode,
      this.otpValue,
      this.email,
      this.changeMobile,
      this.changeEmail,
      this.defaultCountry,
      this.loginWithSocialMedia});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    isNumeric = false;

    Future.delayed(
      const Duration(seconds: 1),
      () {
        if (mounted) {
          textEditingOtpController.text = widget.otpValue!;
        }
      },
    );
    startResendTimer();
  }

  int _remainingTime = 15;
  bool _isResendEnabled = true;
  late Timer _timer;

  void startResendTimer() {
    setState(() {
      _isResendEnabled = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_remainingTime > 0) {
          _remainingTime--;
        } else {
          _timer.cancel();
          _isResendEnabled = true;
          _remainingTime = 0;
        }
      });
    });
  }

  TextEditingController textEditingOtpController = TextEditingController();

  @override
  void dispose() {
    _timer.cancel();
    textEditingOtpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        width: Dimensions.containerWidth,
        child: PopScope(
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
                    BlocListener<AuthUserAuthenticateCubit,
                        AuthUserAuthenticateState>(listener: (context, state) {
                      if (state is UserLoading) {
                        Widgets.showLoader(context);
                      } else if (state is UserSucesss) {
                        Widgets.hideLoder(context);

                        goToWithClear(const ItemHomeScreen());
                      } else if (state is UserFailure) {
                        Widgets.hideLoder(context);
                        if (state.error.isNotEmpty) {
                          showErrorToastMessage(state.error);
                        }
                      }
                    }),
                    BlocListener<AuthOtpVerifyCubit, OtpVerifyState>(
                        listener: (context, state) {
                      if (state is OtpLoading) {
                        Widgets.showLoader(context);
                      } else if (state is OtpSuccess) {
                        Widgets.hideLoder(context);

                        goToWithClear(const ItemHomeScreen());
                      } else if (state is OtpFailure) {
                        Widgets.hideLoder(context);
                        if (state.error.isNotEmpty) {
                          showErrorToastMessage(state.error);
                        }
                      }
                    }),
                    BlocListener<AuthResendOtpCubit, ResendOtpState>(
                        listener: (context, state) {
                      if (state is ResendOtpLoading) {
                        Widgets.showLoader(context);
                      } else if (state is ResendOtpSuccess) {
                        Widgets.hideLoder(context);
                        if (state.otpValue!.isNotEmpty) {
                          textEditingOtpController.text = state.otpValue!;
                        }
                      } else if (state is ResendOtpFailure) {
                        Widgets.hideLoder(context);
                        showErrorToastMessage(state.error);
                      }
                    }),
                  ],
                  child: Stack(
                    children: [
                      Stack(
                        children: [
                          Positioned(
                              right: 0,
                              top: 0,
                              child: SvgPicture.asset(
                                "assets/images/vector_top.svg",
                              )),
                          Positioned(
                            bottom: -20,
                            left: 0,
                            child: IgnorePointer(
                              child: SvgPicture.asset(
                                "assets/images/vector_bottom.svg",
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            bottom: 0,
                            top: 0,
                            right: 0,
                            child: SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: Dimensions.paddingSizeLarge,
                                    vertical: Dimensions.paddingSizeExtraLarge),
                                child: verifyOtpForm(
                                    context: context,
                                    formKey: _formKey,
                                    otp: textEditingOtpController,
                                    remainingTime: _remainingTime,
                                    isResendEnabled: _isResendEnabled,
                                    startResendTimer: startResendTimer,
                                    whereOtpSend:
                                        "Verification code was sent to your Phone number:${widget.countryCode} ${widget.number}",
                                    verifyOtp: () {
                                      if (_formKey.currentState!.validate()) {
                                        if (widget.routeString == "Login") {
                                          context
                                              .read<AuthUserAuthenticateCubit>()
                                              .userAuthenticate(
                                                  context: context,
                                                  phoneNumber: widget.number!,
                                                  phoneCountry: widget
                                                          .countryCode!
                                                          .startsWith("+")
                                                      ? widget.countryCode!
                                                      : "+${widget.countryCode!}",
                                                  otpValue:
                                                      textEditingOtpController
                                                          .text);
                                        } else {
                                          context
                                              .read<AuthOtpVerifyCubit>()
                                              .otpVerification(
                                                  context: context,
                                                  phone: widget.number,
                                                  otpValue:
                                                      textEditingOtpController
                                                          .text,
                                                  countryCode: widget
                                                          .countryCode!
                                                          .startsWith("+")
                                                      ? widget.countryCode!
                                                      : "+${widget.countryCode!}",
                                                  email: widget.email,
                                                  changeEmail:
                                                      widget.changeEmail,
                                                  changeMobile:
                                                      widget.changeMobile,
                                                  defaultCountry:
                                                      widget.defaultCountry,
                                                  loginWithGoogle: widget
                                                      .loginWithSocialMedia);
                                        }
                                      }
                                    },
                                    resendOtp: () async {
                                      startResendTimer();
                                      setState(() {
                                        _remainingTime = 15;
                                        _isResendEnabled = false;
                                      });
                                      context
                                          .read<AuthResendOtpCubit>()
                                          .resendOtp(
                                            phone: widget.number,
                                            phoneCountry: widget.countryCode!
                                                    .startsWith("+")
                                                ? widget.countryCode!
                                                : "+${widget.countryCode!}",
                                          );
                                    }),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ))),
        ),
      ),
    );
  }
}
