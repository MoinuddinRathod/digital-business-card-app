import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  profile_view,
  new_connection,
  connection_request,
  request_accepted,
}

class NotificationModel {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String senderId;
  final String? senderName;
  final DateTime timestamp;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.senderId,
    this.senderName,
    required this.timestamp,
    this.isRead = false,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      type: NotificationType.values.firstWhere(
        (e) => e.toString().split('.').last == data['type'],
        orElse: () => NotificationType.profile_view,
      ),
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'],
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isRead: data['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type.toString().split('.').last,
      'title': title,
      'body': body,
      'senderId': senderId,
      'senderName': senderName,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': isRead,
    };
  }
}
