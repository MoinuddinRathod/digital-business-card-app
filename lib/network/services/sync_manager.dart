import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/directory_model.dart';
import '../../profile/models/user_profile_model.dart';
import 'local_db_service.dart';
import 'firestore_service.dart';
import 'app_open_detector.dart';

/// SyncManager handles all synchronization between Firestore and local DB
/// - Full sync (first app open of the day)
/// - Incremental sync (normal usage)
/// - Single record sync (profile/settings updates)
class SyncManager {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseHelper _localRepo = DatabaseHelper.instance;
  final FirestoreService _firestoreService = FirestoreService();
  final AppOpenDetector _appOpenDetector = AppOpenDetector();

  static final SyncManager _instance = SyncManager._internal();
  factory SyncManager() => _instance;
  SyncManager._internal();

  /// Check if sync is needed and perform appropriate sync
  /// Detects:
  /// 1. First app open of the day - performs full sync
  /// 2. User change (login with different account) - performs full sync
  /// 3. Normal usage - performs incremental sync
  /// 4. View-only users - skips sync
  Future<void> checkAndSyncIfNeeded() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    // Check if user is view-only (never sync)
    if (await _isViewOnlyUser(userId)) {
      log('View-only user detected, skipping sync');
      return;
    }

    // Get current user's display name if available
    String? currentUsername;
    try {
      final userDoc = await _db.collection('users').doc(userId).get();
      currentUsername = userDoc.data()?['displayName'] as String?;
    } catch (e) {
      log('Error fetching user display name: $e');
    }

    // Check if first open today OR user has changed
    final shouldFullSync = await _appOpenDetector.isFirstOpenTodayOrUserChanged(
      currentUserId: userId,
      currentUsername: currentUsername,
    );

    if (shouldFullSync) {
      // First app open of the day OR user change detected - perform full sync
      if (currentUsername != null) {
        log('🔄 User detected: $currentUsername - performing full sync');
      } else {
        log('🔄 First app open today - performing daily refresh');
      }
      await performFullSync();
    } else {
      // Same user, already opened today - perform incremental sync
      log('⚡ Incremental sync - fetching only changes');
      await performIncrementalSync();
    }
  }

  /// Full sync - fetches all required records
  Future<void> performFullSync() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    try {
      // 1. Fetch user's directory IDs
      final userDoc = await _db.collection('users').doc(userId).get();
      final directoryIds = List<String>.from(
        userDoc.data()?['directories'] ?? [],
      );

      // 2. Fetch all directories and merge (use local if unchanged, else update modifiedAt)
      if (directoryIds.isNotEmpty) {
        final directories = await _firestoreService.fetchDirectoriesInChunks(
          directoryIds,
        );
        await _localRepo.mergeDirectories(directories);
      }

      // 3. Fetch all connections and merge
      final connections = await _firestoreService.fetchAllConnections(userId);
      await _localRepo.mergeConnections(userId, connections);

      // 4. Fetch all profiles and merge
      final profiles = await _firestoreService.fetchAllProfiles(userId);
      await _localRepo.mergeProfiles(userId, profiles);

      // 5. Fetch directory members for each directory and merge
      for (final dirId in directoryIds) {
        final members = await _firestoreService.fetchAllDirectoryMembers(dirId);
        await _localRepo.mergeDirectoryMembers(dirId, members);
      }

      // 6. Update sync metadata (full + incremental seed for next run)
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);
      await _localRepo.updateSyncMetadata(
        syncKey: 'directories_full_sync',
        lastFullSyncAt: todayDate,
      );
      await _localRepo.updateSyncMetadata(
        syncKey: 'directories_incremental_sync',
        lastSyncAt: now,
      );

      log('Full sync completed successfully');
    } catch (e) {
      log('Full sync error: $e');
      // Don't throw - allow app to use cached data
    }
  }

  /// Incremental sync - fetches only changed records
  Future<void> performIncrementalSync() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    try {
      // Get last sync timestamp
      final lastSyncAt = await _localRepo.getLastSyncTimestamp(
        'directories_incremental_sync',
      );
      if (lastSyncAt == null) {
        // No previous sync, perform full sync instead
        await performFullSync();
        return;
      }

      // 1. Get user's directory IDs
      final userDoc = await _db.collection('users').doc(userId).get();
      final directoryIds = List<String>.from(
        userDoc.data()?['directories'] ?? [],
      );

      // 2. Fetch only changed directories and merge (update modifiedAt when changed)
      if (directoryIds.isNotEmpty) {
        final changedDirectories = await _firestoreService
            .fetchChangedDirectories(directoryIds, lastSyncAt);
        await _localRepo.mergeDirectories(changedDirectories);
      }

      // 3. Fetch only changed connections and merge
      final changedConnections = await _firestoreService
          .fetchChangedConnections(userId, lastSyncAt);
      await _localRepo.mergeConnections(userId, changedConnections);

      // 4. Fetch only changed profiles and merge
      final changedProfiles = await _firestoreService.fetchChangedProfiles(
        userId,
        lastSyncAt,
      );
      await _localRepo.mergeProfiles(userId, changedProfiles);

      // 5. Fetch changed directory members and merge
      for (final dirId in directoryIds) {
        final changedMembers = await _firestoreService
            .fetchChangedDirectoryMembers(dirId, lastSyncAt);
        await _localRepo.mergeDirectoryMembers(dirId, changedMembers);
      }

      // 6. Update sync metadata
      await _localRepo.updateSyncMetadata(
        syncKey: 'directories_incremental_sync',
        lastSyncAt: DateTime.now(),
      );

      log('Incremental sync completed successfully');
    } catch (e) {
      log('Incremental sync error: $e');
      // Don't throw - allow app to use cached data
    }
  }

  /// Sync specific records (for profile/settings updates)
  Future<void> syncSpecificRecords({
    required List<String> userIds,
    List<String>? directoryIds,
    List<String>? profileIds,
  }) async {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return;

    try {
      // 1. Sync affected user profiles
      if (userIds.isNotEmpty) {
        for (final userId in userIds) {
          // Fetch all profiles for this user
          final profilesSnapshot = await _db
              .collection('users')
              .doc(userId)
              .collection('profiles')
              .get();

          final profiles = profilesSnapshot.docs
              .map((doc) => UserProfileModel.fromFirestore(doc.data()))
              .toList();

          await _localRepo.saveProfiles(profiles);
        }
      }

      // 2. Sync specific profiles if provided
      if (profileIds != null && profileIds.isNotEmpty) {
        for (final userId in userIds) {
          final profilesSnapshot = await _db
              .collection('users')
              .doc(userId)
              .collection('profiles')
              .where(FieldPath.documentId, whereIn: profileIds)
              .get();

          final profiles = profilesSnapshot.docs
              .map((doc) => UserProfileModel.fromFirestore(doc.data()))
              .toList();

          await _localRepo.updateProfiles(profiles);
        }
      }

      // 3. Sync directory members if directories provided
      if (directoryIds != null && directoryIds.isNotEmpty) {
        for (final dirId in directoryIds) {
          if (userIds.isNotEmpty) {
            // Fetch specific members
            final membersSnapshot = await _db
                .collection('directories')
                .doc(dirId)
                .collection('members')
                .where(FieldPath.documentId, whereIn: userIds)
                .get();

            final members = membersSnapshot.docs.map((doc) {
              return DirectoryMember.fromFirestore(doc.id, doc.data());
            }).toList();

            await _localRepo.updateDirectoryMembers(dirId, members);
          }
        }
      }

      // 4. Sync directories if provided
      if (directoryIds != null && directoryIds.isNotEmpty) {
        final directoriesSnapshot = await _db
            .collection('directories')
            .where(FieldPath.documentId, whereIn: directoryIds)
            .get();

        final directories = directoriesSnapshot.docs
            .map((doc) => DirectoryModel.fromFirestore(doc))
            .toList();

        await _localRepo.updateDirectories(directories);
      }

      log('Single record sync completed successfully');
    } catch (e) {
      log('Single record sync error: $e');
      rethrow; // Re-throw for immediate feedback on profile updates
    }
  }

  /// Check if user is view-only
  Future<bool> _isViewOnlyUser(String userId) async {
    try {
      // Check if user has any directory with view_only role
      final directories = await _localRepo.getAllDirectories();
      for (final dir in directories) {
        final member = await _localRepo.getDirectoryMember(dir.id!, userId);
        if (member?.role == 'view_only') {
          return true;
        }
      }
      return false;
    } catch (e) {
      log('Error checking view-only status: $e');
      return false;
    }
  }

  /// Perform full sync immediately (called on login)
  /// This ensures fresh data when user logs in
  Future<void> performFullSyncOnLogin() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    // Get user display name for logging
    String? username;
    try {
      final userDoc = await _db.collection('users').doc(userId).get();
      username = userDoc.data()?['displayName'] as String?;
    } catch (e) {
      log('Error fetching user display name: $e');
    }

    log('📱 Performing full sync on login - User: ${username ?? userId}');
    await performFullSync();
  }

  /// Clear all local data and sync metadata (on logout)
  /// Also clears app open tracking to trigger full sync on next login
  Future<void> clearLocalData() async {
    await _localRepo.deleteAllData();
    await _localRepo.clearSyncMetadata();
    await _appOpenDetector.clearAllData();
    log('Local data and sync metadata cleared');
  }
}
