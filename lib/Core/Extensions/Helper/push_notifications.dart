// ignore_for_file: empty_catches

import 'dart:collection';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';

late AndroidNotificationChannel channel;
late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

bool _localNotificationsReady = false;

// لمنع تكرار نفس الإشعار (خصوصًا مع بعض الأجهزة/الرومات)
final Set<String> _processedMessageIds = HashSet<String>();

bool _markMessageAsProcessed(String? messageId) {
  if (messageId == null || messageId.isEmpty)
    return true; // data-only ممكن ما فيها id
  if (_processedMessageIds.contains(messageId)) return false;
  _processedMessageIds.add(messageId);
  return true;
}

/// 1) تهيئة Local Notifications + Android Channel + foreground presentation options
Future<void> setupFlutterNotifications() async {
  if (_localNotificationsReady) return;

  channel = const AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  // إنشاء Channel على Android
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  // iOS: كيف تعرض إشعار لما التطبيق مفتوح
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  _localNotificationsReady = true;
}

/// 2) عرض إشعار محلي عند وصول رسالة من Firebase (Foreground)
Future<void> showFlutterNotificationFromFirebase(RemoteMessage message) async {
  if (!_localNotificationsReady) {
    await setupFlutterNotifications();
  }

  // منع التكرار
  if (!_markMessageAsProcessed(message.messageId)) return;

  // إذا كانت الرسالة "notification payload"
  final RemoteNotification? notification = message.notification;
  final AndroidNotification? android = message.notification?.android;

  String? title = notification?.title;
  String? body = notification?.body;

  // إذا كانت الرسالة "data-only" (بدون notification)
  // لازم الباكند يبعث title/body داخل data
  title ??= message.data['title']?.toString();
  body ??= message.data['body']?.toString();

  if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
    // ما في شيء لعرضه
    return;
  }

  // على Android نعرض باستخدام Local Notifications
  if (!kIsWeb) {
    await flutterLocalNotificationsPlugin.show(
      (message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString())
          .hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: 'launch_background', // تأكدي الأيقونة موجودة
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data), // مهم للضغط على الإشعار
    );
  }
}

/// 3) تهيئة local notifications (click handler)
Future<void> initializeNotifications() async {
  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('launch_background');

  const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse:
        (NotificationResponse notificationResponse) async {
      final payload = notificationResponse.payload;
      if (payload == null || payload.isEmpty) return;

      try {
        final Map<String, dynamic> data =
            jsonDecode(payload) as Map<String, dynamic>;
        handleNotificationClick(data['route']?.toString(), data);
      } catch (_) {}
    },
  );
}

/// 4) طلب صلاحيات + listeners + token
///
/// استدعيها مرة واحدة داخل main() بعد initializeNotifications()
Future<void> startFcmNotifications() async {
  await setupFlutterNotifications();

  // صلاحيات (iOS + Android 13+)
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  // توكن أول مرة + رفعه للباكند
  await _syncFcmTokenToBackend();

  // تحديث التوكن لاحقًا
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    await _syncFcmTokenToBackend(tokenOverride: newToken);
  });

  // Foreground
  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    await showFlutterNotificationFromFirebase(message);
  });

  // المستخدم ضغط إشعار والتطبيق كان بالخلفية
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    final data = message.data;
    handleNotificationClick(data['route']?.toString(), data);
  });

  // المستخدم فتح التطبيق من إشعار والتطبيق كان مغلق (terminated)
  final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMessage != null) {
    final data = initialMessage.data;
    handleNotificationClick(data['route']?.toString(), data);
  }
}

Future<void> _syncFcmTokenToBackend({String? tokenOverride}) async {
  try {
    final fcmToken =
        tokenOverride ?? await FirebaseMessaging.instance.getToken();

    print("============== FCM TOKEN ==============");
    print(fcmToken);
    print("=======================================");

    if (fcmToken == null || fcmToken.isEmpty) return;

    // await sl<ApiClient>().post(
    //   Config.fcmUpdate,
    //   {"fcm": fcmToken},
    // );
  } catch (_) {}
}

void handleNotificationClick(String? route, dynamic data) {
  if (token.isEmpty) {
    showErrorToastMessage("Please Login first");
    return;
  }

  if (route == null || route.isEmpty) return;

  // TODO: routing حسب مشروعك
}
