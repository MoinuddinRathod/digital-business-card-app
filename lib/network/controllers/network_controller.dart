import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/local_storage_service.dart';
import '../../contact_sync/data/models/contact_model.dart';
import '../../profile/models/user_profile_model.dart';
import '../../widgets/loading_dialogue.dart';
import 'dart:math' hide log;
import '../views/member_profile_view.dart';
import '../services/local_db_service.dart';
import '../../notifications/services/notification_service.dart';
import '../../notifications/models/notification_model.dart';

class NetworkController extends GetxController
    with GetTickerProviderStateMixin {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  RxList<UserProfileModel> connectionsList = <UserProfileModel>[].obs;
  RxList<UserProfileModel> suggestedConnections = <UserProfileModel>[].obs;
  RxList<ContactModel> syncedContactsList = <ContactModel>[].obs;
  RxBool isLoadingConnections = false.obs;
  RxBool isLoadingSuggestions = false.obs;
  RxBool isLoadingSynced = false.obs;
  RxBool isHasConnections = false.obs;
  RxBool isSuggestionShowd = false.obs;
  // redundant variable removed: isConnected
  // Search Logic
  RxString searchQuery = ''.obs;
  RxList<UserProfileModel> get filteredConnections {
    if (searchQuery.isEmpty || tabIndex.value != 0) return connectionsList;
    return connectionsList
        .where((profile) {
          final name =
              "${profile.personalInfo?.firstName} ${profile.personalInfo?.lastName}"
                  .toLowerCase();
          return name.contains(searchQuery.value.toLowerCase().trim());
        })
        .toList()
        .obs;
  }

  // Synced Contacts Search Logic
  RxString syncedSearchQuery = ''.obs;
  RxList<ContactModel> get filteredSyncedContacts {
    if (syncedSearchQuery.isEmpty) return syncedContactsList;
    return syncedContactsList
        .where((contact) {
          final name = contact.displayName.toLowerCase();
          final phone = contact.phoneNumber.toLowerCase();
          final query = syncedSearchQuery.value.toLowerCase();
          return name.contains(query) || phone.contains(query);
        })
        .toList()
        .obs;
  }

  RxInt tabIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      tabIndex.value = tabController.index;
      changeTitle();
    });
    checkContacts();
    fetchConnections();
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  late TabController tabController;
  RxString title = "Connected with me".obs;

  // firebase
  final db = FirebaseFirestore.instance;

  // fetch connections with offline-first approach
  Future<void> fetchConnections() async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null) return;

    try {
      // STEP 1: Sync with Firestore in background
      await _syncConnectionsFromFirestore(myUid);
      // STEP 2: Load from local DB FIRST (offline-first)
      await _loadConnectionsFromLocalDB(myUid);
    } catch (e) {
      log("Error in fetchConnections: $e");
    }
  }

  /// Load connections from local SQLite database (instant, offline-first)
  Future<void> _loadConnectionsFromLocalDB(String myUid) async {
    try {
      // Get connections from local DB
      final localConnections = await DatabaseHelper.instance.getAllConnections(
        myUid,
      );

      if (localConnections.isEmpty) {
        log('📭 No local connections found');
        return;
      }

      log('📦 Loaded ${localConnections.length} connections from local DB');

      // Fetch profiles for each connection from local DB
      List<UserProfileModel> profiles = [];

      for (var conn in localConnections) {
        final targetUserId = conn['target_user_id'] as String?;

        if (targetUserId == null) continue;

        // Try to get profile from local DB, honoring special_profile_id if present
        final specialProfileId = conn['special_profile_id'] as String?;
        UserProfileModel? profile;

        if (specialProfileId != null) {
          profile = await DatabaseHelper.instance.getProfile(
            targetUserId,
            specialProfileId,
          );
        }

        // Fallback to primary profile if no special profile or if special profile not found locally
        profile ??= await DatabaseHelper.instance
            .fetchUserProfileBySelectedProfile(
              userId: myUid,
              targetUserId: targetUserId,
            );

        // Fallback to primary profile if no special profile or if special profile not found locally
        profile ??= await _getProfileFromLocalDB(targetUserId);
        log("profile: : : : : : : $profile");
        if (profile != null) {
          profile.userId = targetUserId;
          // Ensure special_profile_id is set on the model so UI knows about it
          profile.specialProfileId = specialProfileId;
          profiles.add(profile);
          isConnected[targetUserId] = true;
        }
      }

      // Update UI immediately with local data
      if (profiles.isNotEmpty) {
        connectionsList.assignAll(profiles);
        log('✅ Loaded ${profiles.length} connection profiles from local DB');
      }
    } catch (e) {
      log('❌ Error loading from local DB: $e');
    }
  }

  /// Get profile from local SQLite database
  Future<UserProfileModel?> _getProfileFromLocalDB(String userId) async {
    try {
      final profile = await DatabaseHelper.instance.getPrimaryProfile(userId);
      return profile;
    } catch (e) {
      log('Error getting profile from local DB for $userId: $e');
      return null;
    }
  }

  /// Sync connections from Firestore (background sync)
  Future<void> _syncConnectionsFromFirestore(String myUid) async {
    try {
      // Get last sync time for incremental fetching
      final lastSyncTime = LocalStorageService().getLastConnectionsSyncTime();
      Query query = db.collection('users').doc(myUid).collection('connections');

      // If we have a last sync time, only fetch modified documents
      if (lastSyncTime != null) {
        query = query.where('modifiedAt', isGreaterThan: lastSyncTime);
      }

      final snapshot = await query.get();

      // If no changes, skip
      if (snapshot.docs.isEmpty && lastSyncTime != null) {
        log('✅ No connection changes detected');
        return;
      }
      isLoadingConnections.value = true;

      log(
        '📥 Fetched ${snapshot.docs.length} connection changes from Firestore',
      );

      // OPTIMIZATION: Fetch my directories once to reuse
      final myUserDoc = await db.collection('users').doc(myUid).get();
      final List<String> myDirectoryIds = List<String>.from(
        myUserDoc.data()?['directories'] ?? [],
      );

      List<UserProfileModel> fetchedProfiles = [];

      // Parallelize fetching for performance optimization
      final futures = snapshot.docs.map((doc) async {
        final targetUserId = doc.id;

        // Check if connection is deleted
        final data = doc.data() as Map<String, dynamic>?;
        if (data?['isDeleted'] == true) {
          // Remove from local list
          connectionsList.removeWhere((p) => p.userId == targetUserId);
          isConnected[targetUserId] = false;
          return null;
        }

        if (data?['isConnected'] == false) {
          connectionsList.removeWhere((p) => p.userId == targetUserId);
          await DatabaseHelper.instance.deleteConnection(myUid, targetUserId);
          isConnected[targetUserId] = false;
          return null;
        }

        final profile = await _getEffectiveProfile(
          myUid,
          targetUserId,
          myDirectoryIds,
        );

        if (profile != null) {
          profile.userId = targetUserId;

          return profile;
        } else {
          // Fallback: If absolutely nothing found, create dummy or skip
          if (data != null) {
            try {
              final dummy = UserProfileModel.fromFirestore(data);
              dummy.userId = targetUserId;
              return dummy;
            } catch (e) {
              log('Error creating dummy profile for $targetUserId: $e');
              return null;
            }
          }
          return null;
        }
      }).toList();

      final results = await Future.wait(futures);
      fetchedProfiles = results.whereType<UserProfileModel>().toList();

      for (var profile in fetchedProfiles) {
        if (profile.userId != null) {
          isConnected[profile.userId!] = true;
        }
      }

      // If this is an incremental fetch, merge with existing list
      if (lastSyncTime != null) {
        // Merge new/updated connections with existing list

        final existingIds = connectionsList.map((p) => p.userId).toSet();
        for (var profile in fetchedProfiles) {
          if (existingIds.contains(profile.userId)) {
            // Update existing
            final index = connectionsList.indexWhere(
              (p) => p.userId == profile.userId,
            );
            if (index != -1) {
              connectionsList[index] = profile;
            }
          } else {
            // Add new
            connectionsList.add(profile);
          }
        }
      } else {
        // Full fetch - replace all
        connectionsList.assignAll(fetchedProfiles);
      }

      // Store current sync time
      LocalStorageService().storeLastConnectionsSyncTime(time: DateTime.now());

      // Save connections to local DB
      try {
        final connectionsToSave = <Map<String, dynamic>>[];
        for (var doc in snapshot.docs) {
          final data = doc.data() as Map<String, dynamic>?;
          if (data == null) continue;
          if (data['isConnected'] == false) {
            connectionsList.removeWhere((p) => p.userId == doc.id);
            isConnected[doc.id] = false;
          } else {
            connectionsToSave.add({
              'user_id': myUid,
              'target_user_id': doc.id,
              'special_profile_id':
                  data['view_special_profile_id'], // P2P mapping
              'phoneNumber': data['phoneNumber'],
              'displayName': data['displayName'],
              'modifiedAt': data['modifiedAt'] as Timestamp?,
              'syncedAt': data['syncedAt'] as Timestamp?,
              'initiatedBy': data['initiatedBy'],
            });
          }
        }

        if (connectionsToSave.isNotEmpty) {
          log('💾 Saving ${connectionsToSave.length} connections to local DB');
          await DatabaseHelper.instance.mergeConnections(
            myUid,
            connectionsToSave,
          );

          // Also save the fetched profiles to local DB for offline access
          if (fetchedProfiles.isNotEmpty) {
            await DatabaseHelper.instance.saveProfiles(fetchedProfiles);
            log('💾 Saved ${fetchedProfiles.length} profiles to local DB');
          }

          // Also save profiles to local DB
          if (fetchedProfiles.isNotEmpty) {
            await DatabaseHelper.instance.mergeProfiles(myUid, fetchedProfiles);
          }

          log('✅ Connections and profiles saved to local DB successfully');
        }
      } catch (e, stackTrace) {
        log("❌ Error saving connections to local DB: $e");
        log("Stack trace: $stackTrace");
      }
    } catch (e) {
      log("❌ Error syncing from Firestore: $e");
    } finally {
      isLoadingConnections.value = false;
      // After fetching connections, if list is empty, fetch suggestions
      if (connectionsList.isEmpty) {
        fetchSuggestedConnections();
      }
    }
  }

  // Fetch suggested connections (random users when no connections layout)
  Future<void> fetchSuggestedConnections() async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null) return;

    try {
      isLoadingSuggestions.value = true;
      // Fetch users excluding current user
      // Note: 'isNotEqualTo' filters are sometimes limited in combination with other filters/orders
      // For a demo/simple app, we can fetch a batch and filter client-side or use a simple query
      final querySnapshot = await db
          .collection('users')
          .where('user_id', isNotEqualTo: myUid)
          .limit(20)
          .get();

      List<UserProfileModel> suggestions = [];

      for (var doc in querySnapshot.docs) {
        final userId = doc.id;

        // Skip if already connected (client-side check for now as efficient "not in" queries are harder)
        if (isConnected.containsKey(userId) && isConnected[userId] == true) {
          continue;
        }

        // Fetch their default profile
        final profile = await _fetchDefaultProfile(userId);
        if (profile != null) {
          profile.userId = userId;
          suggestions.add(profile);
        }
      }

      suggestedConnections.assignAll(suggestions);
    } catch (e) {
      log("Error fetching suggestions: $e");
    } finally {
      isLoadingSuggestions.value = false;
    }
  }

  /// Determines the profile to show based on priority:
  /// 1. Profile-to-Profile (P2P)
  /// 2. Directory-Based (First Common Directory)
  /// 3. Default Profile
  Future<UserProfileModel?> _getEffectiveProfile(
    String myUid,
    String targetUid,
    List<String> myDirectoryIds,
  ) async {
    // 1. Check Profile-to-Profile (P2P)
    // Does TARGET have a specific profile for ME?
    try {
      final p2pDoc = await db
          .collection('users')
          .doc(myUid)
          .collection('connections')
          .doc(targetUid)
          .get();

      if (p2pDoc.exists) {
        final data = p2pDoc.data();
        if (data != null && data.containsKey('view_special_profile_id')) {
          String? p2pProfileId = data['view_special_profile_id'] as String?;
          if (p2pProfileId != null) {
            final profile = await _fetchProfileById(targetUid, p2pProfileId);
            if (profile != null) {
              return profile;
            }
          }
        }
      }
    } catch (e) {
      // Ignore P2P error, proceed to next strategy
    }

    // 2. Check Directory-Based
    if (myDirectoryIds.isNotEmpty) {
      try {
        final targetUserDoc = await db.collection('users').doc(targetUid).get();
        final List<String> targetDirectoryIds = List<String>.from(
          targetUserDoc.data()?['directories'] ?? [],
        );

        // Find common directories (intersection)
        final commonDirs = myDirectoryIds
            .where((id) => targetDirectoryIds.contains(id))
            .toList();

        for (final dirId in commonDirs) {
          // Check if Target has a specific profile set for this directory
          final memberDoc = await db
              .collection('directories')
              .doc(dirId)
              .collection('members')
              .doc(targetUid)
              .get();

          if (memberDoc.exists) {
            final data = memberDoc.data();
            if (data != null && data.containsKey('selectedProfileId')) {
              String? dirProfileId = data['selectedProfileId'] as String?;
              if (dirProfileId != null) {
                final profile = await _fetchProfileById(
                  targetUid,
                  dirProfileId,
                );
                if (profile != null) return profile;
              }
            }
          }
        }
      } catch (e) {
        // Ignore, proceed
      }
    }

    // 3. Default Profile
    return _fetchDefaultProfile(targetUid);
  }

  Future<UserProfileModel?> _fetchProfileById(
    String userId,
    String profileId,
  ) async {
    try {
      final doc = await db
          .collection('users')
          .doc(userId)
          .collection('profiles')
          .doc(profileId)
          .get();
      if (doc.exists && doc.data() != null) {
        return UserProfileModel.fromFirestore(doc.data()!);
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  Future<UserProfileModel?> _fetchDefaultProfile(String userId) async {
    try {
      final query = await db
          .collection('users')
          .doc(userId)
          .collection('profiles')
          .where('isPrimary', isEqualTo: 1)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        return UserProfileModel.fromFirestore(query.docs.first.data());
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  // for fetching synced contacts
  Future<void> fetchSyncedContacts() async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null) return;

    try {
      isLoadingSynced.value = true;

      // Get last sync time for incremental fetching
      final lastSyncTime = LocalStorageService().getLastCheckTime();
      DateTime? modifiedAfter;
      if (lastSyncTime > 0) {
        modifiedAfter = DateTime.fromMillisecondsSinceEpoch(lastSyncTime);
      }

      final registeredContacts = await DatabaseHelper.instance.getAllContacts(
        isRegistered: true,
      );
      final unregisteredContacts = await DatabaseHelper.instance
          .getAllContacts();

      // If this is an incremental fetch, merge with existing list
      if (modifiedAfter != null) {
        final existingPhoneNumbers = syncedContactsList
            .map((c) => c.phoneNumber)
            .toSet();

        for (var contact in [...registeredContacts, ...unregisteredContacts]) {
          if (existingPhoneNumbers.contains(contact.phoneNumber)) {
            // Update existing
            final index = syncedContactsList.indexWhere(
              (c) => c.phoneNumber == contact.phoneNumber,
            );
            if (index != -1) {
              syncedContactsList[index] = contact;
            }
          } else {
            // Add new
            syncedContactsList.add(contact);
          }
        }
      } else {
        // Full fetch - replace all
        syncedContactsList.assignAll([
          ...registeredContacts,
          ...unregisteredContacts,
        ]);
      }

      // Store current sync time
      LocalStorageService().storeLastCheckTime(
        time: DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      log("Error fetching synced contacts: $e");
    } finally {
      isLoadingSynced.value = false;
    }
  }

  // bool for fetch connection or not
  RxBool isFetch = false.obs;

  // Connect User Atomic Transaction
  Future<void> connectUser(ContactModel contactData) async {
    isFetch.value = true;
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    final targetUid = contactData.registeredUid;

    if (myUid == null || targetUid == null) {
      Get.snackbar("Error", "Invalid user data");
      return;
    }

    try {
      showLoadingDialogue();
      // 1. Fetch My details for the connection entry
      final myProfileSnapshot = await db
          .collection('users')
          .doc(myUid)
          .collection('profiles')
          .where('isPrimary', isEqualTo: 1)
          .limit(1)
          .get();

      String myName = 'Unknown';
      String myPhone = '';

      if (myProfileSnapshot.docs.isNotEmpty) {
        final data = myProfileSnapshot.docs.first.data();
        final profile = UserProfileModel.fromFirestore(data);
        myName =
            '${profile.personalInfo?.firstName} ${profile.personalInfo?.lastName}';
        if (profile.personalInfo?.mobile.isNotEmpty == true) {
          myPhone = profile.personalInfo!.mobile.first;
        }
      }

      // 2. Run Transaction
      await db.runTransaction((transaction) async {
        final myConnectionRef = db
            .collection('users')
            .doc(myUid)
            .collection('connections')
            .doc(targetUid);

        final targetConnectionRef = db
            .collection('users')
            .doc(targetUid)
            .collection('connections')
            .doc(myUid);
        final myConnDoc = await transaction.get(myConnectionRef);
        final targetConnDoc = await transaction.get(targetConnectionRef);

        if (myConnDoc.exists || targetConnDoc.exists) {
          return;
        }

        // Write My Connection (Me -> Target)
        transaction.set(myConnectionRef, {
          'uid': targetUid,
          'isConnected': true,
          'phoneNumber': contactData.phoneNumber,
          'displayName': contactData.displayName,
          'syncedAt': FieldValue.serverTimestamp(),
          'modifiedAt': FieldValue.serverTimestamp(),
          'initiatedBy': myUid,
        });

        // Write Target Connection (Target -> Me)
        transaction.set(targetConnectionRef, {
          'uid': myUid,
          'phoneNumber': myPhone,
          'displayName': myName,
          'syncedAt': FieldValue.serverTimestamp(),
          'modifiedAt': FieldValue.serverTimestamp(),
          'initiatedBy': myUid,
        });
      });

      // 3. Trigger Notification - SEND TO TARGET USER, NOT SENDER
      log(
        '🔔 CONNECTION: Sending notification to TARGET user $targetUid about new connection from $myUid ($myName)',
      );
      await NotificationService.triggerNotification(
        receiverId: targetUid,
        type: NotificationType.new_connection,
        title: "New Connection",
        body: "$myName is now connected with you.",
        senderName: myName,
      );

      log('✅ Notification sent to target user $targetUid');
      contactData.isConnected = true;
      isConnected[targetUid] = true;
      await DatabaseHelper.instance.updateContact(contactData);
      Get.back();
    } catch (e) {
      Get.back();
      Get.closeAllSnackbars();
      log("❌ ERROR in quick connect: $e");
    }
  }

  // Connect User from contacts
  Future<void> connectUserFromConnection(UserProfileModel userProfile) async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    final targetUid = userProfile.userId;

    if (myUid == null || targetUid == null) {
      Get.snackbar("Error", "Invalid user data");
      return;
    }

    try {
      showLoadingDialogue();
      // Fetch My details for the connection entry
      final myProfileSnapshot = await db
          .collection('users')
          .doc(myUid)
          .collection('profiles')
          .where('isPrimary', isEqualTo: 1)
          .limit(1)
          .get();

      String myName = 'Unknown';
      String myPhone = '';

      if (myProfileSnapshot.docs.isNotEmpty) {
        final data = myProfileSnapshot.docs.first.data();
        final profile = UserProfileModel.fromFirestore(data);
        myName =
            '${profile.personalInfo?.firstName} ${profile.personalInfo?.lastName}';
        if (profile.personalInfo?.mobile.isNotEmpty == true) {
          myPhone = profile.personalInfo!.mobile.first;
        }
      }

      // Run Transaction
      await db.runTransaction((transaction) async {
        final myConnectionRef = db
            .collection('users')
            .doc(myUid)
            .collection('connections')
            .doc(targetUid);

        final targetConnectionRef = db
            .collection('users')
            .doc(targetUid)
            .collection('connections')
            .doc(myUid);

        final myConnDoc = await transaction.get(myConnectionRef);
        final targetConnDoc = await transaction.get(targetConnectionRef);

        // if (myConnDoc.exists || targetConnDoc.exists) {
        //   return;
        // }

        // Write My Connection (Me -> Target)
        transaction.set(myConnectionRef, {
          'uid': targetUid,
          'isConnected': true,
          'phoneNumber': userProfile.personalInfo?.mobile.first,
          'displayName':
              '${userProfile.personalInfo?.firstName} ${userProfile.personalInfo?.lastName}',
          'syncedAt': FieldValue.serverTimestamp(),
          'modifiedAt': FieldValue.serverTimestamp(),
          'initiatedBy': myUid,
        });

        // Write Target Connection (Target -> Me)
        transaction.set(targetConnectionRef, {
          'uid': myUid,
          'isConnected': true,
          'phoneNumber': myPhone,
          'displayName': myName,
          'syncedAt': FieldValue.serverTimestamp(),
          'modifiedAt': FieldValue.serverTimestamp(),
          'initiatedBy': myUid,
        });
      });

      // Trigger Notification - SEND TO TARGET USER, NOT SENDER
      log(
        '🔔 CONNECTION: Sending notification to TARGET user $targetUid about new connection from $myUid ($myName)',
      );
      await NotificationService.triggerNotification(
        receiverId: targetUid,
        type: NotificationType.new_connection,
        title: "New Connection",
        body: "$myName is now connected with you.",
        senderName: myName,
      );

      log('✅ Notification sent to target user $targetUid');
      await DatabaseHelper.instance.updateConnectStatus(targetUid, true);
      isConnected[userProfile.userId!] = true;
      isConnected[targetUid] = true;
      Get.back();
    } catch (e) {
      Get.back();
      log("❌ ERROR in connectUserFromConnection: $e");
    }
  }

  // search controller
  TextEditingController searchController = TextEditingController();

  // change title based on tab
  void changeTitle() {
    if (tabIndex.value == 0) {
      searchQuery.value = "";
      searchController.clear();
      title.value = "Connected with me";
      fetchConnections();
    } else {
      searchQuery.value = "";
      searchController.clear();
      title.value = "Directories";
    }
  }

  // get member profile
  Rx<UserProfileModel> memberProfile = Rx<UserProfileModel>(UserProfileModel());

  // fetch member profile with profile id
  Future<void> fetchMemberProfile(String userId, String profileId) async {
    try {
      showLoadingDialogue();
      final profileDoc = await _db
          .collection('users')
          .doc(userId)
          .collection('profiles')
          .doc(profileId)
          .get();
      if (profileDoc.exists) {
        memberProfile.value = UserProfileModel.fromFirestore(
          profileDoc.data()!,
        );
        memberProfile.value.userId = userId;

        // Trigger Profile View Notification
        trackProfileView(userId);
      }
      Get.back();
    } catch (e) {
      Get.back();
      log("error to fetch member profile: $e");
    }
  }

  Future<void> trackProfileView(String targetUserId) async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null || myUid == targetUserId) {
      log('⚠️ Cannot track: myUid=$myUid, targetUserId=$targetUserId');
      return;
    }

    try {
      log('👀 PROFILE VIEW INITIATED | Viewer: $myUid → Target: $targetUserId');

      // Fetch my name
      final myUserDoc = await _db.collection('users').doc(myUid).get();
      final myName = myUserDoc.data()?['displayName'] ?? 'Someone';

      log('ℹ️ Viewer name: $myName');

      // Use the new profile view notification method with daily frequency limiting
      await NotificationService.triggerProfileViewNotification(
        receiverId: targetUserId,
        viewingUserId: myUid,
        senderName: myName,
      );
    } catch (e) {
      log("❌ ERROR in trackProfileView: $e");
    }
  }

  // Check contacts against Firebase in batches
  Future<void> checkContacts({bool isAuto = true}) async {
    if (isAuto) {
      final lastCheckTime = LocalStorageService().getLastCheckTime();
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      final timeDiff = currentTime - lastCheckTime;

      if (timeDiff < 24 * 60 * 60 * 1000) {
        print("Already checked contacts in last 24 hours");
        return;
      }

      print("Starting contact check...");
      LocalStorageService().storeLastCheckTime(time: currentTime);
    }

    DatabaseHelper db = DatabaseHelper.instance;
    final userRef = _db.collection('users');

    try {
      int totalChunks = await db.getPageCount();
      int updatedCount = 0;

      for (int i = 0; i < totalChunks; i++) {
        try {
          List<ContactModel> contacts = await db.getContactsInChunk(
            offset: i * 100,
          );

          // Filter only unregistered contacts
          List<ContactModel> unregisteredContacts = contacts
              .where((c) => c.isRegistered == 0)
              .toList();

          if (unregisteredContacts.isEmpty) continue;

          // Batch query: get all phone numbers at once
          List<String> phoneNumbers = unregisteredContacts
              .map((c) => c.phoneNumber)
              .toList();

          // Query Firebase with 'in' operator (max 30 at a time)
          for (int j = 0; j < phoneNumbers.length; j += 30) {
            int end = (j + 30 < phoneNumbers.length)
                ? j + 30
                : phoneNumbers.length;
            List<String> batch = phoneNumbers.sublist(j, end);

            final userDocs = await userRef
                .where('username', whereIn: batch)
                .get();

            // Create a map for quick lookup
            Map<String, String> registeredUsers = {
              for (var doc in userDocs.docs)
                if (doc.data()['isDeleted'] != true)
                  doc.data()['username'] as String: doc.id,
            };

            // Update contacts in local database
            for (var contact in unregisteredContacts) {
              if (registeredUsers.containsKey(contact.phoneNumber)) {
                contact.isRegistered = true;
                contact.registeredUid = registeredUsers[contact.phoneNumber];

                // Fetch profile data for registered contact
                final profile = await _fetchDefaultProfile(
                  contact.registeredUid!,
                );
                if (profile != null && !profile.isDeleted) {
                  contact.profileImage = profile.profileImage;
                  contact.cardName = profile.cardName;
                }

                await db.updateContact(contact);
                updatedCount++;
              }
            }

            // Rate limiting: small delay between batches
            if (j + 30 < phoneNumbers.length) {
              await Future.delayed(Duration(milliseconds: 100));
            }
          }

          print("Processed chunk ${i + 1}/$totalChunks");
        } catch (e) {
          print("Error processing chunk $i: $e");
          continue;
        }
      }

      print("Contact check complete. Updated $updatedCount contacts.");
    } catch (e) {
      print("Fatal error during contact check: $e");
      rethrow;
    }
  }

  // is connected
  RxMap<String, bool> isConnected = RxMap<String, bool>();

  // disconnect user
  Future<void> disconnectUser(String userId) async {
    try {
      isFetch.value = true;
      showLoadingDialogue();
      final myUid = FirebaseAuth.instance.currentUser?.uid;
      if (myUid == null) {
        Get.back();
        log("Invalid user data");
        return;
      }
      await _db
          .collection('users')
          .doc(myUid)
          .collection('connections')
          .doc(userId)
          .set({
            'isConnected': false,
            'modifiedAt': FieldValue.serverTimestamp(),
          });
      await _db
          .collection('users')
          .doc(userId)
          .collection('connections')
          .doc(myUid)
          .set({
            'isConnected': false,
            'modifiedAt': FieldValue.serverTimestamp(),
          });
      final userDoc = await _db.collection('users').doc(userId).get();

      final user = await DatabaseHelper.instance.getContactByPhoneNumber(
        userDoc.data()!['username'],
      );

      if (user != null) {
        user.isConnected = false;
        await DatabaseHelper.instance.updateConnectStatus(userId, false);
        await DatabaseHelper.instance.deleteConnection(myUid, userId);
        isConnected[userId] = false;
      }
      isConnected.update(userId, (value) => false);
      Get.back();
    } catch (e) {
      Get.back();
      log("Error Failed to disconnect user: $e");
    }
  }

  // Scan Feature
  Future<void> scanAndConnect({required String qrString}) async {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  CircularProgressIndicator(color: Colors.lightGreen),
                  SizedBox(height: 20),
                  Text(
                    "Just moment...",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );

    try {
      // 1. Fetch potential users (excluding current user)
      final myUid = FirebaseAuth.instance.currentUser?.uid;
      if (myUid == null) {
        Get.back();
        return;
      }

      // here we will differentiate userid and profile id by split
      final parts = qrString.split(',');
      final userID = parts[0];
      final profileID = parts[1];

      // Fetch their default profile
      final profilesSnapshot = await db
          .collection('users')
          .doc(userID)
          .collection('profiles')
          .where('profile_id', isEqualTo: profileID)
          .get();

      UserProfileModel? userProfile;

      if (profilesSnapshot.docs.isNotEmpty) {
        userProfile = UserProfileModel.fromFirestore(
          profilesSnapshot.docs.first.data(),
        );
      } else {
        // Fallback to any profile
        final anyProfileSnapshot = await db
            .collection('users')
            .doc(userID)
            .collection('profiles')
            .limit(1)
            .get();
        if (anyProfileSnapshot.docs.isNotEmpty) {
          userProfile = UserProfileModel.fromFirestore(
            anyProfileSnapshot.docs.first.data(),
          );
        }
      }

      if (userProfile != null) {
        memberProfile.value = userProfile;
        memberProfile.value.userId = userID;
        Get.back();
        Get.off(() => MemberProfileView());
      } else {
        Get.back();
        Get.snackbar("Scan Result", "User found but no profile available.");
      }
    } catch (e) {
      Get.back();
      log("Scan error: $e");
      Get.snackbar("Error", "Scan failed. Please try again.");
    }
  }
}
