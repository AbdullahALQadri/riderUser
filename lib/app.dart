import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:riden_user_app/Config/Localization/app_localizations.dart';
import 'package:riden_user_app/Config/Routes/app_routes.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Core/Security/device_security_service.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Core/Widgets/security_warning_dialog.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/auth_tabs_screen.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/Splash/initial_screen.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Cubit/localizations_cubit.dart';
import 'package:riden_user_app/injection_container.dart';

/// The root widget of the application.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        context.read<LanguageCubit>().loadCurrentLanguage();
        return BlocBuilder<LanguageCubit, LanguageState>(
          builder: (context, state) {
            if (state is LanguageLoader) {
              appLocale = Locale(state.language ?? "ar");
            }
            return MaterialApp(
              navigatorKey: navigatorKey,
              navigatorObservers: [BotToastNavigatorObserver()],
              builder: BotToastInit(),
              theme: ThemeData(
                fontFamily: 'Gilroy Regular',
              ),
              supportedLocales: const [
                Locale('en', 'US'),
                Locale('ar', 'AR'),
              ],
              locale: appLocale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              debugShowCheckedModeBanner: false,
              home: const SecurityGate(),
            );
          },
        );
      },
    );
  }
}

/// Wrapper that runs root/jailbreak detection on first build,
/// then shows InitialScreen.
class SecurityGate extends StatefulWidget {
  const SecurityGate({super.key});

  @override
  State<SecurityGate> createState() => _SecurityGateState();
}

class _SecurityGateState extends State<SecurityGate> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _runSecurityCheck();
  }

  Future<void> _runSecurityCheck() async {
    final securityService = sl<DeviceSecurityService>();
    final isCompromised = await securityService.isDeviceCompromised();

    if (mounted) {
      setState(() => _checked = true);
      if (isCompromised) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showSecurityWarningDialog(context);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return const InitialScreen();
  }
}

/// Concrete SessionExpiryHandler that shows a toast and navigates
/// to the login screen when the session expires (HTTP 419).
class AppSessionExpiryHandler implements SessionExpiryHandler {
  @override
  void onSessionExpired() {
    showErrorToastMessage('Session expired. Please log in again.');
    Future.delayed(const Duration(seconds: 1), () {
      final context = navigatorKey.currentContext;
      if (context != null) {
        sl<SessionManager>().clearSession();
        goToWithClear(const AuthTabsScreen(initialTabIndex: 0));
      }
    });
  }
}

/// Abstract interface for session expiry handler.
abstract class SessionExpiryHandler {
  void onSessionExpired();
}
