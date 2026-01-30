import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../network/controllers/directory_controller.dart';
import '../../network/controllers/network_controller.dart';
import '../../network/models/directory_model.dart';
import '../../profile/models/user_profile_model.dart';
import '../../widgets/loading_dialogue.dart';
import '../../core/services/local_storage_service.dart';
import '../../network/services/local_db_service.dart';
import '../../dashboard/controllers/dashboard_controller.dart';

class ManageVisibilityController extends GetxController
    with GetTickerProviderStateMixin {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final NetworkController _networkController = Get.find<NetworkController>();
  final DirectoryController _directoryController =
      Get.find<DirectoryController>();
  final LocalStorageService _storage = LocalStorageService();

  late TabController tabController;

  // Connections and Directories with their current profile assignments
  RxList<UserProfileModel> connections = <UserProfileModel>[].obs;
  RxList<DirectoryModel> directories = <DirectoryModel>[].obs;
  RxMap<String, String> directoryProfileIds = <String, String>{}.obs;

  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    _loadInitialData();
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  Future<void> _loadInitialData() async {
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return;

    try {
      isLoading.value = true;

      // Load connections directly from local DB (don't depend on NetworkController state)
      final localConnections = await DatabaseHelper.instance.getAllConnections(
        myUid,
      );

      List<UserProfileModel> connectionProfiles = [];
      for (var conn in localConnections) {
        final targetUserId = conn['target_user_id'] as String?;
        if (targetUserId == null) continue;

        // Get profile from local DB
        final profile = await DatabaseHelper.instance.getPrimaryProfile(
          targetUserId,
        );
        if (profile != null) {
          profile.userId = targetUserId;
          profile.specialProfileId = conn['special_profile_id'] as String?;
          connectionProfiles.add(profile);
        }
      }

      connections.assignAll(connectionProfiles);

      // Load directories from DirectoryController (this is usually already loaded)
      directories.assignAll(_directoryController.directories);

      // Fetch our selected profile for each directory
      for (var dir in directories) {
        if (dir.id != null) {
          final member = await DatabaseHelper.instance.getDirectoryMember(
            dir.id!,
            myUid,
          );
          if (member?.selectedProfileId != null) {
            directoryProfileIds[dir.id!] = member!.selectedProfileId!;
          }
        }
      }

      // Trigger background sync if needed (once a day)
      _checkAndTriggerSync();
    } catch (e) {
      log("Error loading initial visibility data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _checkAndTriggerSync() async {
    final lastSyncAt = _storage.getLastConnectionsSyncTime();
    final now = DateTime.now();

    // If never synced or last sync was > 24 hours ago
    if (lastSyncAt == null || now.difference(lastSyncAt).inHours >= 24) {
      log("Triggering daily background sync for visibility settings");
      _syncFromFirestore();
    }
  }

  Future<void> _syncFromFirestore() async {
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return;

    try {
      // 1. Sync Connections (profile assignments are inside connection docs)
      await _networkController.fetchConnections();
      connections.assignAll(_networkController.connectionsList);

      // 2. Sync Directories
      await _directoryController.fetchDirectories();
      directories.assignAll(_directoryController.directories);

      _storage.storeLastConnectionsSyncTime(time: DateTime.now());
      log("Background visibility sync completed");
    } catch (e) {
      log("Error during background sync: $e");
    }
  }

  // Update Connection Profile Visibility
  Future<void> updateConnectionProfile(
    String targetUid,
    String profileId,
  ) async {
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return;

    try {
      // Update the connection document
      await _db
          .collection('users')
          .doc(myUid)
          .collection('connections')
          .doc(targetUid)
          .update({
            'special_profile_id': profileId,
            'modifiedAt': FieldValue.serverTimestamp(),
          });

      await _db
          .collection('users')
          .doc(targetUid)
          .collection('connections')
          .doc(myUid)
          .update({
            'view_special_profile_id': profileId,
            'modifiedAt': FieldValue.serverTimestamp(),
          });

      Get.snackbar("Success", "Profile assigned to this contact");
    } catch (e) {
      // If doc doesn't exist, we might need to create it or handle error
      // Assuming connection exists if we are in contacts tab
      Get.snackbar("Error", "Failed to assign profile: $e");
    }
  }

  // Update Directory Profile Visibility
  Future<void> updateDirectoryProfile(
    String directoryId,
    String profileId,
  ) async {
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return;

    try {
      showLoadingDialogue();

      // 1. Update Firestore
      await _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .doc(myUid)
          .update({
            'selectedProfileId': profileId,
            'modifiedAt': FieldValue.serverTimestamp(),
          });

      // 2. Update Local SQLite
      final db = await DatabaseHelper.instance.database;
      await db.update(
        'directory_members',
        {
          'selected_profile_id': profileId,
          'modified_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'directory_id = ? AND user_id = ?',
        whereArgs: [directoryId, myUid],
      );

      // 3. Update Observable List locally
      directoryProfileIds[directoryId] = profileId;
      directoryProfileIds.refresh();

      Get.back(); // Close loading
      Get.snackbar('Success', 'Visibility updated for directory');
    } catch (e) {
      Get.back();
      log("Error updating directory profile: $e");
      Get.snackbar('Error', 'Failed to update visibility');
    }
  }

  String getProfileName(String? profileId) {
    if (profileId == null || profileId.isEmpty) return 'Default';
    final dashController = Get.find<DashboardController>();
    final profile = dashController.profiles.firstWhereOrNull(
      (p) => p.profileId == profileId,
    );
    return profile?.cardName ?? 'Card';
  }
}
