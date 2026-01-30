import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityModel {
  String? id;
  String directoryId;
  String
  type; // 'add_member', 'remove_member', 'change_role', 'create_directory', etc.
  String actorId; // Who performed the action
  String targetUserId; // Who was the target (if applicable)
  String targetUserName; // Cached name for display
  DateTime? timestamp;

  ActivityModel({
    this.id,
    required this.directoryId,
    required this.type,
    required this.actorId,
    required this.targetUserId,
    required this.targetUserName,
    this.timestamp,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'directoryId': directoryId,
      'type': type,
      'actorId': actorId,
      'targetUserId': targetUserId,
      'targetUserName': targetUserName,
      'timestamp': timestamp ?? FieldValue.serverTimestamp(),
    };
  }

  factory ActivityModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ActivityModel(
      id: doc.id,
      directoryId: data['directoryId'] ?? '',
      type: data['type'] ?? '',
      actorId: data['actorId'] ?? '',
      targetUserId: data['targetUserId'] ?? '',
      targetUserName: data['targetUserName'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
    );
  }
}
