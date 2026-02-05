import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../models/notification_model.dart';
import '../controllers/notification_controller.dart';
import '../../network/services/local_db_service.dart';
import 'send_notification_service.dart';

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

      // Create Android notification channel
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'high_importance_channel',
        'High Importance Notifications',
        description: 'This channel is used for important notifications',
        importance: Importance.max,
      );

      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);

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
      // Use set with merge to avoid errors if user document doesn't exist
      await _db
          .collection('users')
          .doc(user.uid)
          .set({
            'fcmToken': token,
            'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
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

  /// Send notification by saving to Firestore and sending FCM directly
  static Future<void> triggerNotification({
    required String receiverId,
    required NotificationType type,
    required String title,
    required String body,
    String? senderName,
    String? imageUrl,
  }) async {
    final senderId = _auth.currentUser?.uid;
    if (senderId == null) {
      log('❌ Cannot send notification: User not authenticated');
      return;
    }

    // Don't send notification to self
    if (senderId == receiverId) {
      log('⚠️ Cannot send notification to self');
      return;
    }

    try {
      log(
        '📤 Sending ${type.toString().split('.').last} notification | To: $receiverId, From: $senderId',
      );

      // Step 1: Verify receiver exists
      final receiverDoc = await _db.collection('users').doc(receiverId).get();
      if (!receiverDoc.exists) {
        log('❌ ERROR: Receiver user document does not exist: $receiverId');
        return;
      }

      log('✅ Receiver document verified: $receiverId');

      // Step 2: Save notification to Firestore
      final notification = NotificationModel(
        id: '',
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

      log('✅ Notification saved | ID: ${docRef.id}');

      // Step 3: Send FCM notification directly
      await _sendFcmNotification(
        receiverId: receiverId,
        title: title,
        body: body,
        imageUrl: imageUrl,
        data: {
          'notificationId': docRef.id,
          'type': type.toString().split('.').last,
          'senderId': senderId,
          'senderName': senderName ?? '',
        },
      );
    } catch (e) {
      log('❌ ERROR in triggerNotification: $e');
    }
  }

  /// Send FCM notification using HTTP v1 API
  static Future<void> _sendFcmNotification({
    required String receiverId,
    required String title,
    required String body,
    String? imageUrl,
    Map<String, dynamic>? data,
  }) async {
    try {
      // Fetch receiver's FCM token
      final receiverDoc = await _db.collection('users').doc(receiverId).get();
      final fcmToken = receiverDoc.data()?['fcmToken'] as String?;

      if (fcmToken == null || fcmToken.isEmpty) {
        log(
          '⚠️ No FCM token for receiver $receiverId - notification saved to Firestore only',
        );
        return;
      }

      log('📱 FCM token found: ${fcmToken.substring(0, 20)}...');

      // Send notification using FCM HTTP v1 API
      final success = await SendNotificationService.sendNotificationUsingApi(
        token: fcmToken,
        title: title,
        body: body,
        imageUrl: imageUrl,
        data: data,
      );

      if (success) {
        log('✅ FCM notification sent successfully to $receiverId');
      } else {
        log('⚠️ FCM notification failed to send to $receiverId');
      }
    } catch (e) {
      log('❌ Error sending FCM notification: $e');
    }
  }

  /// Show local notification for user (for both app open and background)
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

  /// Trigger profile view notification with daily frequency limiting
  /// Uses the profile that the target user has selected to view the sender's profile
  static Future<void> triggerProfileViewNotification({
    required String receiverId,
    required String viewingUserId,
  }) async {
    // Validate inputs
    if (viewingUserId == receiverId) {
      log('⚠️ User viewing their own profile - notification skipped');
      return;
    }

    if (viewingUserId.isEmpty || receiverId.isEmpty) {
      log(
        '❌ ERROR: Invalid user IDs - viewing=$viewingUserId, receiver=$receiverId',
      );
      return;
    }

    try {
      log('👀 PROFILE VIEW | Viewer: $viewingUserId → Target: $receiverId');

      // Step 1: Check daily frequency limit
      log('🔍 Checking daily frequency limit...');
      final shouldSend = await DatabaseHelper.instance
          .shouldSendProfileViewNotification(
            viewingUserId: viewingUserId,
            targetUserId: receiverId,
          );

      if (!shouldSend) {
        log(
          '⏭️ SKIPPED: Already sent today (viewer=$viewingUserId, target=$receiverId)',
        );
        return;
      }

      log('✅ Frequency check PASSED - proceeding');

      // Step 2: Verify receiver exists
      log('🔍 Verifying receiver exists...');
      final receiverDoc = await _db.collection('users').doc(receiverId).get();
      if (!receiverDoc.exists) {
        log('❌ ERROR: Receiver not found: $receiverId');
        return;
      }

      log('✅ Receiver verified: $receiverId');

      // Step 2b: Get sender name from the profile that target user selected
      log('📋 Fetching sender profile name...');
      String senderName = 'Someone';

      // Get the profile that the target user has selected to view the viewer
      final selectedProfile = await DatabaseHelper.instance
          .fetchUserProfileBySelectedProfile(
            userId: viewingUserId,
            targetUserId: receiverId,
          );

      if (selectedProfile != null) {
        senderName = selectedProfile.cardName.isNotEmpty
            ? selectedProfile.cardName
            : '${selectedProfile.personalInfo?.firstName ?? ''} ${selectedProfile.personalInfo?.lastName ?? ''}'
                  .trim();
        log('✅ Sender profile found: $senderName');
      } else {
        // Fallback to primary profile if no selected profile found
        log('⚠️ No selected profile found, falling back to primary profile');
        final primaryProfile = await DatabaseHelper.instance.getPrimaryProfile(
          viewingUserId,
        );

        if (primaryProfile != null) {
          senderName =
              '${primaryProfile.personalInfo?.firstName ?? ''} ${primaryProfile.personalInfo?.lastName ?? ''}'
                  .trim();
          log('✅ Primary profile used: $senderName');
        }
      }

      // Step 3: Save notification to Firestore
      log('💾 Saving notification...');
      final notification = NotificationModel(
        id: '',
        type: NotificationType.profile_view,
        title: 'Profile Viewed',
        body: '$senderName viewed your profile.',
        senderId: viewingUserId,
        senderName: senderName,
        timestamp: DateTime.now(),
      );

      final notifDocRef = await _db
          .collection('users')
          .doc(receiverId)
          .collection('notifications')
          .add(notification.toFirestore());

      log('✅ SAVED | users/$receiverId/notifications/${notifDocRef.id}');

      // Step 4: Send FCM notification
      log('📱 Sending FCM...');
      await _sendFcmNotification(
        receiverId: receiverId,
        title: 'Profile Viewed',
        body: '$senderName viewed your profile.',
        data: {
          'notificationId': notifDocRef.id,
          'type': 'profile_view',
          'senderId': viewingUserId,
          'senderName': senderName,
        },
      );

      // Step 5: Track the profile view in local database
      log('📊 Tracking locally...');
      await DatabaseHelper.instance.trackProfileView(
        viewingUserId: viewingUserId,
        targetUserId: receiverId,
      );

      log(
        '✅ COMPLETE | Profile view notification sent and tracked | Sender: $senderName',
      );
    } catch (e) {
      log('❌ ERROR in profile view notification: $e');
    }
  }
}
