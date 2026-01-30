import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/directory_model.dart';
import '../../profile/models/user_profile_model.dart';

/// FirestoreService handles all remote data fetching from Firestore
/// This is the only class that directly queries Firestore
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  /// Fetch directories in chunks (handles > 30 IDs)
  Future<List<DirectoryModel>> fetchDirectoriesInChunks(
    List<String> directoryIds,
  ) async {
    final allDirectories = <DirectoryModel>[];

    for (int i = 0; i < directoryIds.length; i += 30) {
      final chunk = directoryIds.skip(i).take(30).toList();
      final snapshot = await _db
          .collection('directories')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();

      allDirectories.addAll(
        snapshot.docs.map((doc) => DirectoryModel.fromFirestore(doc)),
      );
    }

    return allDirectories;
  }

  /// Fetch only changed directories since lastSyncAt
  Future<List<DirectoryModel>> fetchChangedDirectories(
    List<String> directoryIds,
    DateTime lastSyncAt,
  ) async {
    final allDirectories = <DirectoryModel>[];

    for (int i = 0; i < directoryIds.length; i += 30) {
      final chunk = directoryIds.skip(i).take(30).toList();
      final snapshot = await _db
          .collection('directories')
          .where(FieldPath.documentId, whereIn: chunk)
          .where('modifiedAt', isGreaterThan: Timestamp.fromDate(lastSyncAt))
          .get();

      allDirectories.addAll(
        snapshot.docs.map((doc) => DirectoryModel.fromFirestore(doc)),
      );
    }

    return allDirectories;
  }

  /// Fetch all connections for a user
  Future<List<Map<String, dynamic>>> fetchAllConnections(String userId) async {
    final snapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('connections')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['target_user_id'] = doc.id;
      data['user_id'] = userId;
      return data;
    }).toList();
  }

  /// Fetch only changed connections since lastSyncAt
  Future<List<Map<String, dynamic>>> fetchChangedConnections(
    String userId,
    DateTime lastSyncAt,
  ) async {
    final snapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('connections')
        .where('modifiedAt', isGreaterThan: Timestamp.fromDate(lastSyncAt))
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['target_user_id'] = doc.id;
      data['user_id'] = userId;
      return data;
    }).toList();
  }

  /// Fetch all profiles for a user
  Future<List<UserProfileModel>> fetchAllProfiles(String userId) async {
    final snapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('profiles')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['profile_id'] = doc.id;
      data['user_id'] = userId;
      return UserProfileModel.fromFirestore(data);
    }).toList();
  }

  /// Fetch only changed profiles since lastSyncAt
  Future<List<UserProfileModel>> fetchChangedProfiles(
    String userId,
    DateTime lastSyncAt,
  ) async {
    final snapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('profiles')
        .where('modifiedAt', isGreaterThan: Timestamp.fromDate(lastSyncAt))
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['profile_id'] = doc.id;
      data['user_id'] = userId;
      return UserProfileModel.fromFirestore(data);
    }).toList();
  }

  /// Fetch all directory members
  Future<List<DirectoryMember>> fetchAllDirectoryMembers(
    String directoryId,
  ) async {
    final snapshot = await _db
        .collection('directories')
        .doc(directoryId)
        .collection('members')
        .get();

    return snapshot.docs
        .map((doc) => DirectoryMember.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  /// Fetch only changed directory members since lastSyncAt
  Future<List<DirectoryMember>> fetchChangedDirectoryMembers(
    String directoryId,
    DateTime lastSyncAt,
  ) async {
    final snapshot = await _db
        .collection('directories')
        .doc(directoryId)
        .collection('members')
        .where('modifiedAt', isGreaterThan: Timestamp.fromDate(lastSyncAt))
        .get();

    return snapshot.docs
        .map((doc) => DirectoryMember.fromFirestore(doc.id, doc.data()))
        .toList();
  }
}
