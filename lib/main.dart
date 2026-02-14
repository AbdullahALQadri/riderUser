import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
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
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Core/Widgets/security_warning_dialog.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/Splash/initial_screen.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/login_screen.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Cubit/localizations_cubit.dart';
import 'package:riden_user_app/injection_container.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ملاحظة:
  // إذا بعتِ "data-only" وبدك تظهر إشعار بالخلفية لازم تعملي show local notification هنا.
  // أما إذا بعتِ "notification payload" على Android رح يظهر تلقائيًا بالخلفية.
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Firebase init مرة واحدة فقط
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ Background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // ✅ طلب صلاحيات الإشعارات (iOS + Android 13+)
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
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
  // Load session from encrypted storage into SessionManager
  await sl<SessionManager>().loadFromStorage();

  // Pre-load locale
  final savedLang = sl<StorageService>().getLanguage("lCode");
  if (savedLang != null) {
    appLocale = Locale(savedLang);
  }

  // ✅ Local notifications init + ✅ FCM listeners start (بدون OneSignal)
  await initializeNotifications();
  await startFcmNotifications();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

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

  registerSessionExpiryHandler(_AppSessionExpiryHandler());
}

/// Opens the appBox with AES encryption.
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
    await Hive.deleteBoxFromDisk('appBox');
    await Hive.openBox('appBox', encryptionCipher: cipher);
  }
}

// -----------------------------------------------------------------------------
// Session expiry handler — UI-layer implementation
// -----------------------------------------------------------------------------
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
