import 'dart:async';

import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/email_otp_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Widgets/verify_otp_form.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

class EmailOtpScreen extends StatefulWidget {
  final String? otpValue;
  final String? email;
  final bool? loginWithSocialMedia;
  final bool? changeEmail;
  const EmailOtpScreen(
      {super.key,
      this.otpValue,
      this.email,
      this.loginWithSocialMedia,
      this.changeEmail});

  @override
  State<EmailOtpScreen> createState() => _EmailOtpScreenState();
}

class _EmailOtpScreenState extends State<EmailOtpScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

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
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        body: BlocListener<EmailOtpCubit, EmailOtpState>(
          listener: (context, state) {
            if (state is EmailOtpLoading) {
              Widgets.showLoader(context);
            }
            if (state is OtpSuccessForChangeEmailSate) {
              Widgets.hideLoder(context);

              loginModel = state.loginModel;
              showToastMessage(loginModel?.message ?? "");

              goBack();
            } else if (state is ResendEmailOtpSuccess) {
              Widgets.hideLoder(context);

              textEditingOtpController.text = state.otp;
            } else if (state is EmailOtpFailed) {
              Widgets.hideLoder(context);

              showErrorToastMessage(state.error);
            }
          },
          child: Stack(
            children: [
              Stack(
                children: [
                  Positioned(
                    right: 0,
                    top: 0,
                    child: SvgPicture.asset("assets/images/vector_top.svg"),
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
                              whereOtpSend: widget.email?.isNotEmpty ?? false
                                  ? widget.email ?? ""
                                  : widget.email?.translate(context) ?? "",
                              verifyOtp: () {
                                context
                                    .read<EmailOtpCubit>()
                                    .emailOtpVerifyForChangeEmail(
                                        email: widget.email!,
                                        otp: textEditingOtpController.text);
                              },
                              resendOtp: () async {
                                context
                                    .read<EmailOtpCubit>()
                                    .resendOtpForChangeEmail({
                                  "email": widget.email,
                                  "default_currency_code": "",
                                  "selected_currency_code": "",
                                });

                                startResendTimer();

                                _remainingTime = 15;
                                _isResendEnabled = false;
                              })),
                    ),
                  ),
                ],
              )
            ],
          ),
        ));
  }
}
