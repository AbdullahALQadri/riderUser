import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'package:riden_user_app/Config/Constants/app_config.dart';
import 'package:riden_user_app/Config/Localization/app_localizations.dart';
import 'package:riden_user_app/Config/Routes/app_routes.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/register_cubits.dart';
import 'package:riden_user_app/Core/Extensions/Helper/push_notifications.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Core/Network/session_expiry_handler.dart';
import 'package:riden_user_app/Core/Security/device_security_service.dart';
import 'package:riden_user_app/Core/Mock/mock_config.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Core/Widgets/security_warning_dialog.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/Splash/initial_screen.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/login_screen.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Cubit/localizations_cubit.dart';
import 'package:riden_user_app/injection_container.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Hive with encrypted appBox
  await Hive.initFlutter();
  await _openEncryptedAppBox();
  await Hive.openBox('lanBox');

  // Fail early if SECRET_KEY was not provided at build time.
  if (!kDebugMode && Config.secretKey.isEmpty) {
    throw StateError(
      'SECRET_KEY must be provided via --dart-define=SECRET_KEY=xxx for release builds.',
    );
  }

  // Initialize dependency injection
  await initDependencies();

  // ============================================================================
  // MOCK MODE: Enable this to test the app with fake data (no real API/Firebase)
  // Set to true to use mock data for drivers, bookings, and all API calls.
  // Authentication still works with the real API so you can log in.
  // ============================================================================
  const bool enableMockMode =
      false; // <-- Set to true to use mock data for testing
  if (enableMockMode) {
    MockConfig.instance.enableFullMockMode();
    debugPrint('🧪 MOCK MODE ENABLED - Using fake data for testing');
  }

  // Load session from encrypted storage into SessionManager
  await sl<SessionManager>().loadFromStorage();

  // Pre-load locale so it's available from the very first frame
  final savedLang = sl<StorageService>().getLanguage("lCode");
  if (savedLang != null) {
    appLocale = Locale(savedLang);
  }

  await initializeNotifications();
  await setupOneSignal();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Log Flutter errors instead of silently swallowing them.
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    }
  };

  runApp(
    MultiBlocProvider(
      providers: [
        ...RegisterCubits().providers,
        ChangeNotifierProvider(
          create: (_) => ColorNotifires(),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return const _AppWithLanguage();
        },
      ),
    ),
  );

  // Register the session expiry handler now that navigatorKey is available.
  registerSessionExpiryHandler(_AppSessionExpiryHandler());
}

/// Opens the appBox with AES encryption.
/// On first install, generates a new key and stores it in secure storage.
/// If upgrading from unencrypted box, deletes old data and re-creates.
Future<void> _openEncryptedAppBox() async {
  const secureStorage = FlutterSecureStorage();
  String? encodedKey = await secureStorage.read(key: 'hive_encryption_key');

  if (encodedKey == null) {
    final key = Hive.generateSecureKey();
    encodedKey = base64UrlEncode(key);
    await secureStorage.write(key: 'hive_encryption_key', value: encodedKey);
  }

  final encryptionKey = base64Url.decode(encodedKey);
  final cipher = HiveAesCipher(encryptionKey);

  try {
    await Hive.openBox('appBox', encryptionCipher: cipher);
  } catch (_) {
    // Migration: old unencrypted box — delete and recreate encrypted.
    // User will need to re-login after this one-time upgrade.
    await Hive.deleteBoxFromDisk('appBox');
    await Hive.openBox('appBox', encryptionCipher: cipher);
  }
}

// -----------------------------------------------------------------------------
// Session expiry handler — UI-layer implementation
// -----------------------------------------------------------------------------

/// Concrete [SessionExpiryHandler] that shows a toast and navigates
/// to the login screen when the session expires (HTTP 419).
class _AppSessionExpiryHandler implements SessionExpiryHandler {
  @override
  void onSessionExpired() {
    showErrorToastMessage('Session expired. Please log in again.');
    Future.delayed(const Duration(seconds: 1), () {
      final context = navigatorKey.currentContext;
      if (context != null) {
        sl<SessionManager>().clearSession();
        goToWithClear(const LoginScreen());
      }
    });
  }
}

// -----------------------------------------------------------------------------
// Security gate
// -----------------------------------------------------------------------------

/// Wrapper that runs root/jailbreak detection on first build,
/// then shows InitialScreen.
class _SecurityGate extends StatefulWidget {
  const _SecurityGate();

  @override
  State<_SecurityGate> createState() => _SecurityGateState();
}

class _SecurityGateState extends State<_SecurityGate> {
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

// -----------------------------------------------------------------------------
// App with language support
// -----------------------------------------------------------------------------

/// Wrapper that loads language settings and provides MaterialApp with locale.
class _AppWithLanguage extends StatefulWidget {
  const _AppWithLanguage();

  @override
  State<_AppWithLanguage> createState() => _AppWithLanguageState();
}

class _AppWithLanguageState extends State<_AppWithLanguage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<LanguageCubit>().loadCurrentLanguage();
    });
  }

  @override
  Widget build(BuildContext context) {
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
          home: const _SecurityGate(),
        );
      },
    );
  }
}
