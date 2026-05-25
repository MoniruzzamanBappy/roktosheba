import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'auth_service.dart';

class NotificationService {
  NotificationService._();

  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'roktosheba_high_importance_channel';
  static const String _channelName = 'RoktoSheba Notifications';
  static const String _channelDescription =
      'This channel is used for blood request notifications.';

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
      );

  static Future<void> initialize() async {
    try {
      await _requestPermission();
      await _initializeLocalNotifications();
      await _saveFcmTokenToFirestore();
      _listenForTokenRefresh();
      _listenForegroundMessages();
    } catch (error) {
      // Keep the app usable if web service-worker setup or notification permissions fail.
      // Common web fix: make sure web/firebase-messaging-sw.js exists and is served as JavaScript.
      // ignore: avoid_print
      print('Notification init failed: $error');
    }
  }

  static Future<void> _requestPermission() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings);

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
    );

    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _localNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    await androidPlugin?.createNotificationChannel(_androidChannel);

    await androidPlugin?.requestNotificationsPermission();
  }

  static Future<void> _saveFcmTokenToFirestore() async {
    final user = AuthService.currentUser;

    if (user == null) return;

    final String? token;
    try {
      token = await _firebaseMessaging.getToken();
    } catch (_) {
      return;
    }

    if (token == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'email': user.email,
      'displayName': user.displayName,
      'fcmToken': token,
      'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static void _listenForTokenRefresh() {
    _firebaseMessaging.onTokenRefresh.listen((String token) async {
      final user = AuthService.currentUser;

      if (user == null) return;

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fcmToken': token,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  static void _listenForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final RemoteNotification? notification = message.notification;

      if (notification == null) return;

      showLocalNotification(
        title: notification.title ?? 'RoktoSheba',
        body: notification.body ?? 'You have a new notification.',
      );
    });
  }

  static Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _localNotificationsPlugin.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
  }

  static Future<void> showBloodRequestNotification({
    required String bloodGroup,
    required String district,
    required String hospitalName,
  }) async {
    await showLocalNotification(
      title: '$bloodGroup blood needed',
      body: 'Blood request at $hospitalName, $district',
    );
  }
}
