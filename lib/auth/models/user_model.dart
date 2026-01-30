import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String? uid;
  String? username;
  String? deviceId;
  bool? isDeleted;
  DateTime? timestamp;
  DateTime? scheduledDeletionDate;
  List<String> directories;
  int createdCardCount;
  Map<String, dynamic> extraData; // For flexible "random map" usage

  UserModel({
    this.uid,
    this.username,
    this.deviceId,
    this.timestamp,
    this.isDeleted,
    this.scheduledDeletionDate,
    this.directories = const [],
    this.extraData = const {},
    this.createdCardCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'uid': uid,
      'deviceId': deviceId,
      'timestamp': timestamp != null
          ? Timestamp.fromDate(timestamp!)
          : FieldValue.serverTimestamp(),
      'directories': directories,
      'createdCardCount': createdCardCount,
      'scheduledDeletionDate': scheduledDeletionDate,
      ...extraData,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    // Extract known fields
    final uid = map['uid'] as String?;
    final username = map['username'] as String?;
    final deviceId = map['deviceId'] as String?;
    final deleted = map['isDeleted'] as bool?;
    final timestamp = (map['timestamp'] as Timestamp?)?.toDate();
    final deletionDate = (map['scheduledDeletionDate'] as Timestamp?)?.toDate();
    final directories = List<String>.from(map['directories'] ?? []);
    final createdCardCount = map['createdCardCount'] as int? ?? 0;

    // Collect everything else into extraData
    final knownKeys = {
      'uid',
      'username',
      'deviceId',
      'timestamp',
      'directories',
      'isDeleted',
      'scheduledDeletionDate',
      'createdCardCount',
    };
    final extraData = Map<String, dynamic>.from(map)
      ..removeWhere((key, value) => knownKeys.contains(key));

    return UserModel(
      uid: uid,
      username: username,
      deviceId: deviceId,
      timestamp: timestamp,
      directories: directories,
      createdCardCount: createdCardCount,
      scheduledDeletionDate: deletionDate,
      isDeleted: deleted,
      extraData: extraData,
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    return UserModel.fromMap(doc.data() as Map<String, dynamic>)..uid = doc.id;
  }
}
