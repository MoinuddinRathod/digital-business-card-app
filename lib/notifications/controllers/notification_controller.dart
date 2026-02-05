import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  RxBool isLoading = false.obs;
  StreamSubscription<QuerySnapshot>? _notificationSubscription;

  @override
  void onInit() {
    super.onInit();
    NotificationService.initialize();
  }

  @override
  void onClose() {
    _notificationSubscription?.cancel();
    super.onClose();
  }

  Future<void> fetchNotifications() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      print('⚠️ Cannot fetch notifications: User not authenticated');
      return;
    }

    try {
      isLoading.value = true;
      final snapshot = await _db
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .orderBy('timestamp', descending: true)
          .limit(100) // Limit to prevent loading too much data
          .get()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              print('⚠️ Timeout fetching notifications');
              throw TimeoutException('Notification fetch timeout');
            },
          );

      final fetchedNotifications = snapshot.docs
          .map((doc) => NotificationModel.fromFirestore(doc))
          .toList();

      notifications.assignAll(fetchedNotifications);
      print('✅ Fetched ${fetchedNotifications.length} notifications');
    } on TimeoutException {
      print('❌ Notification fetch timed out');
    } catch (e) {
      print('❌ Error fetching notifications: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      print('⚠️ Cannot mark as read: User not authenticated');
      return;
    }

    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true})
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw TimeoutException('Mark as read timeout');
            },
          );

      final index = notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final current = notifications[index];
        notifications[index] = NotificationModel(
          id: current.id,
          type: current.type,
          title: current.title,
          body: current.body,
          senderId: current.senderId,
          senderName: current.senderName,
          timestamp: current.timestamp,
          isRead: true,
        );
        print('✅ Marked notification $notificationId as read');
      }
    } on TimeoutException {
      print('❌ Mark as read timed out');
    } catch (e) {
      print('❌ Error marking notification as read: $e');
    }
  }
}
