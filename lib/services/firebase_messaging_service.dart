import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

class FirebaseMessagingService {
  static final FirebaseMessagingService instance =
  FirebaseMessagingService._();

  FirebaseMessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  bool get _isSupportedPlatform =>
      !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS);

  Future<String?> initialize() async {
    if (!_isSupportedPlatform) {
      debugPrint('Firebase Messaging is disabled on this platform.');
      return null;
    }

    FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler,
    );

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      'FCM permission: ${settings.authorizationStatus}',
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM foreground message received');
      debugPrint('Title: ${message.notification?.title}');
      debugPrint('Body: ${message.notification?.body}');
      debugPrint('Data: ${message.data}');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('FCM notification opened');
      debugPrint('Data: ${message.data}');
    });

    final token = await _messaging.getToken();

    debugPrint('FCM TOKEN: $token');

    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('FCM TOKEN UPDATED: $newToken');
    });

    return token;
  }

  Future<RemoteMessage?> getInitialMessage() async {
    if (!_isSupportedPlatform) {
      return null;
    }

    return _messaging.getInitialMessage();
  }
}