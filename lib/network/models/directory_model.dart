import 'package:cloud_firestore/cloud_firestore.dart';

class DirectoryModel {
  String? id;
  List<String> admins;
  List<String> viewOnlyMemberIds;
  String name;
  String description;
  String creatorId;
  int memberCount;
  bool isPublic;
  DateTime? createdAt;
  DateTime? modifiedAt;

  DirectoryModel({
    this.id,
    required this.admins,
    this.viewOnlyMemberIds = const [],
    required this.name,
    required this.description,
    required this.creatorId,
    this.memberCount = 0,
    this.isPublic = true,
    this.createdAt,
    this.modifiedAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'admins': admins,
      'viewOnlyMemberIds': viewOnlyMemberIds,
      'name': name,
      'description': description,
      'creatorId': creatorId,
      'memberCount': memberCount,
      'isPublic': isPublic,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'modifiedAt': FieldValue.serverTimestamp(),
    };
  }

  factory DirectoryModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DirectoryModel(
      id: doc.id,
      admins: List<String>.from(data['admins'] ?? []),
      viewOnlyMemberIds: List<String>.from(data['viewOnlyMemberIds'] ?? []),
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      creatorId: data['creatorId'] ?? '',
      memberCount: data['memberCount'] ?? 0,
      isPublic: data['isPublic'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      modifiedAt: (data['modifiedAt'] as Timestamp?)?.toDate(),
    );
  }
}

class DirectoryMember {
  String userId;
  String role; // 'admin', 'member', 'view_only'
  String? selectedProfileId;
  DateTime? joinedAt;
  DateTime? modifiedAt;

  DirectoryMember({
    required this.userId,
    required this.role,
    this.selectedProfileId,
    this.joinedAt,
    this.modifiedAt,
  });

  Map<String, dynamic> toFirestore() {
    int userRole = 2; // Default member
    if (role == 'admin') {
      userRole = 1;
    } else if (role == 'member') {
      userRole = 2;
    } else if (role == 'view_only') {
      userRole = 3;
    }
    return {
      'role': userRole,
      'selectedProfileId': selectedProfileId,
      'joinedAt': joinedAt ?? FieldValue.serverTimestamp(),
      'modifiedAt': FieldValue.serverTimestamp(),
    };
  }

  factory DirectoryMember.fromFirestore(
    String userId,
    Map<String, dynamic> data,
  ) {
    String roleStr = 'member';
    final roleVal = data['role'];
    if (roleVal == 1) roleStr = 'admin';
    if (roleVal == 2) roleStr = 'member';
    if (roleVal == 3) roleStr = 'view_only';

    return DirectoryMember(
      userId: userId,
      role: roleStr,
      selectedProfileId: data['selectedProfileId'],
      joinedAt: (data['joinedAt'] as Timestamp?)?.toDate(),
      modifiedAt: (data['modifiedAt'] as Timestamp?)?.toDate(),
    );
  }
}
