import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../models/notification_model.dart';
import '../controllers/notification_controller.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static String token = '';

  static Future<void> initialize() async {
    try {
      // Initialize local notifications
      await _initializeLocalNotifications();

      // 1. Request Permission
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      log('📱 Notification permission status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        log('✅ User granted notification permission');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        log('⚠️ Provisional notification permission granted');
      } else {
        log(
          '⚠️ User declined notification permission - app will work but no push notifications',
        );
      }

      // 2. Get Token (may be null if permissions not granted)
      String? fcmToken = await _messaging.getToken();
      if (fcmToken != null && fcmToken.isNotEmpty) {
        log('🔑 FCM Token obtained: ${fcmToken.substring(0, 20)}...');
        NotificationService.token = fcmToken;
        await saveTokenToFirestore(fcmToken);
      } else {
        log('⚠️ FCM Token is null/empty - notifications may not work');
      }

      // 3. Listen for token refresh
      _messaging.onTokenRefresh.listen((newToken) async {
        if (newToken.isNotEmpty) {
          log('🔄 FCM Token refreshed: ${newToken.substring(0, 20)}...');
          NotificationService.token = newToken;
          final user = _auth.currentUser;
          if (user != null) {
            await saveTokenToFirestore(newToken);
          }
        }
      });

      // 4. Handle Foreground Messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        log('📨 Foreground message received: ${message.messageId}');
        _showLocalNotification(message);
      });

      // 5. Handle Background/Terminated Click (App opened via notification)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        log('🎯 App opened from notification click');
        _handleNotificationClick(message);
      });

      // 6. Check for Initial Message (App launched from terminated state via notification)
      try {
        RemoteMessage? initialMessage = await _messaging.getInitialMessage();
        if (initialMessage != null) {
          log('🚀 App launched from terminated state via notification');
          _handleNotificationClick(initialMessage);
        }
      } catch (e) {
        log('⚠️ Error checking initial message: $e');
      }
    } catch (e) {
      log('❌ Error initializing notifications: $e');
    }
  }

  static Future<void> _initializeLocalNotifications() async {
    try {
      const AndroidInitializationSettings androidInitializationSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosInitializationSettings =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings initializationSettings =
          InitializationSettings(
            android: androidInitializationSettings,
            iOS: iosInitializationSettings,
          );

      await flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _handleLocalNotificationResponse,
      );

      log('✅ Local notifications initialized');
    } catch (e) {
      log('❌ Error initializing local notifications: $e');
    }
  }

  static void _handleLocalNotificationResponse(
    NotificationResponse notificationResponse,
  ) {
    try {
      log('📲 Local notification tapped: ${notificationResponse.payload}');
      // Parse payload if it contains data
      if (notificationResponse.payload?.isNotEmpty ?? false) {
        // Navigate to notifications screen
        if (Get.currentRoute != '/notifications') {
          Get.toNamed('/notifications');
        }

        // Refresh notifications
        try {
          if (Get.isRegistered<NotificationController>()) {
            Get.find<NotificationController>().fetchNotifications();
          }
        } catch (e) {
          log('⚠️ Error refreshing notifications: $e');
        }
      }
    } catch (e) {
      log('❌ Error handling local notification response: $e');
    }
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      final notification = message.notification;
      if (notification == null) return;

      const AndroidNotificationDetails androidNotificationDetails =
          AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            channelDescription:
                'This channel is used for important notifications',
            importance: Importance.max,
            priority: Priority.high,
            showWhen: true,
            enableVibration: true,
            playSound: true,
            fullScreenIntent: true,
          );

      const DarwinNotificationDetails iosNotificationDetails =
          DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails,
        iOS: iosNotificationDetails,
      );

      await flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title ?? 'New Notification',
        notification.body ?? '',
        notificationDetails,
        payload: message.data.toString(),
      );

      log('✅ Local notification shown: ${notification.title}');

      // Always try to refresh notifications in controller
      try {
        if (Get.isRegistered<NotificationController>()) {
          Get.find<NotificationController>().fetchNotifications();
        }
      } catch (e) {
        log('⚠️ Error refreshing notifications: $e');
      }
    } catch (e) {
      log('❌ Error showing local notification: $e');
    }
  }

  static Future<void> saveTokenToFirestore(String token) async {
    final user = _auth.currentUser;
    if (user == null) {
      log('⚠️ Cannot save token: User not authenticated');
      return;
    }

    if (token.isEmpty) {
      log('⚠️ Cannot save token: Token is empty');
      return;
    }

    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .update({
            'fcmToken': token,
            'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
          })
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              log('⚠️ Timeout saving FCM token to Firestore');
            },
          );
      log('✅ FCM token saved to Firestore for user ${user.uid}');
    } on FirebaseException catch (e) {
      log('❌ Firebase error saving token: ${e.code} - ${e.message}');
    } catch (e) {
      log('❌ Error saving token to Firestore: $e');
    }
  }

  static void _handleNotificationClick(RemoteMessage message) {
    try {
      log('📨 Notification clicked: ${message.data}');

      // Navigate to notifications screen
      if (Get.currentRoute != '/notifications') {
        Get.toNamed('/notifications');
      }

      // Optionally, refresh notifications list
      try {
        if (Get.isRegistered<NotificationController>()) {
          Get.find<NotificationController>().fetchNotifications();
        }
      } catch (e) {
        log('⚠️ Error refreshing notifications on click: $e');
      }
    } catch (e) {
      log('❌ Error handling notification click: $e');
    }
  }

  // Send notification via FCM and show locally
  static Future<void> triggerNotification({
    required String receiverId,
    required NotificationType type,
    required String title,
    required String body,
    String? senderName,
  }) async {
    final senderId = _auth.currentUser?.uid;
    if (senderId == null) {
      log('❌ Cannot send notification: User not authenticated');
      return;
    }

    try {
      // Step 1: Always save notification to Firestore (for in-app display)
      final notification = NotificationModel(
        id: '', // Firestore will generate
        type: type,
        title: title,
        body: body,
        senderId: senderId,
        senderName: senderName,
        timestamp: DateTime.now(),
      );

      final docRef = await _db
          .collection('users')
          .doc(receiverId)
          .collection('notifications')
          .add(notification.toFirestore());

      log('✅ Notification saved to Firestore for $receiverId');

      // Step 2: Show local notification to the receiver if they are online
      // This is done through a Cloud Function or direct app call
      try {
        // Try to call Cloud Function for server-side push
        final functionCalled = await _callCloudFunction(
          receiverId: receiverId,
          title: title,
          body: body,
          type: type.toString().split('.').last,
          senderName: senderName ?? 'Unknown',

          notificationId: docRef.id,
        );

        if (functionCalled) {
          log('✅ FCM notification sent via Cloud Function to $receiverId');
        } else {
          log(
            '⚠️ Cloud Function not available, will show via Firestore listener',
          );
        }
      } catch (e) {
        log('⚠️ Error calling Cloud Function: $e');
      }
    } catch (e) {
      log('❌ Error triggering notification: $e');
    }
  }

  // Show local notification for user (for both app open and background)
  static Future<void> showNotificationLocally({
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      const AndroidNotificationDetails androidNotificationDetails =
          AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            channelDescription:
                'This channel is used for important notifications',
            importance: Importance.max,
            priority: Priority.high,
            showWhen: true,
            enableVibration: true,
            playSound: true,
            fullScreenIntent: true,
          );

      const DarwinNotificationDetails iosNotificationDetails =
          DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails,
        iOS: iosNotificationDetails,
      );

      await flutterLocalNotificationsPlugin.show(
        title.hashCode,
        title,

        body,
        notificationDetails,
        payload: payload ?? '',
      );

      log('✅ Local notification displayed: $title');
    } catch (e) {
      log('❌ Error showing local notification: $e');
    }
  }

  // Helper to call Cloud Function dynamically
  static Future<bool> _callCloudFunction({
    required String receiverId,
    required String title,
    required String body,
    required String type,
    required String senderName,
    String? notificationId,
  }) async {
    try {
      // Try to import and use firebase_functions if available
      final httpCallable = await Future.delayed(Duration.zero, () async {
        // This approach allows graceful fallback if package not available
        // In production, add: firebase_functions: ^2.2.0 to pubspec.yaml
        // Then uncomment the code below:

        /*
        final firebaseFunctions = FirebaseFunctions.instance;
        final callable = firebaseFunctions.httpsCallable('sendNotification');

        await callable.call({
          'receiverId': receiverId,
          'title': title,
          'body': body,
          'type': type,
          'senderName': senderName,
          'notificationId': notificationId,
        });
        return true;
        */

        // For now, return false to indicate Cloud Function not available
        return false;
      });

      return httpCallable;
    } catch (e) {
      log('Cloud Function call error: $e');
      return false;
    }
  }
}
