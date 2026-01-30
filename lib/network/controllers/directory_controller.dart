import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../widgets/loading_dialogue.dart';
import '../models/directory_model.dart';
import '../models/activity_model.dart';
import '../../profile/models/user_profile_model.dart';
import '../../core/services/local_storage_service.dart';
import '../services/local_db_service.dart';
import '../services/sync_manager.dart';
import 'network_controller.dart';

class DirectoryController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  RxList<DirectoryModel> directories = <DirectoryModel>[].obs;
  RxList<DirectoryModel> get filteredDirectories {
    final ctr = Get.find<NetworkController>();
    if (ctr.searchQuery.value.isEmpty || ctr.tabController.index != 1)
      return directories;
    return directories
        .where((dir) {
          final name = (dir.name).toString().toLowerCase();
          final description = (dir.description).toString().toLowerCase();
          final query = ctr.searchQuery.value.toLowerCase();
          return name.contains(query) || description.contains(query);
        })
        .toList()
        .obs;
  }

  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDirectories();
  }

  // create dir
  Future<void> createDirectory(String name, String description) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    try {
      isLoading.value = true;
      final newDirectory = DirectoryModel(
        name: name,
        admins: [userId],
        description: description,
        creatorId: userId,
        memberCount: 1 + selectedProfiles.length,
      );

      final batch = _db.batch();
      final now = DateTime.now();

      // 1. Create Directory Doc
      final docRef = _db.collection('directories').doc();
      final directoryData = newDirectory.toFirestore();
      directoryData['modifiedAt'] = FieldValue.serverTimestamp();
      batch.set(docRef, directoryData);

      // 2. Add Creator as Admin Member
      final creatorMemberRef = docRef.collection('members').doc(userId);
      batch.set(
        creatorMemberRef,
        DirectoryMember(
          userId: userId,
          role: 'admin',
          joinedAt: now,
        ).toFirestore(),
      );

      // 3. Update Creator's User Doc directories list
      batch.update(_db.collection('users').doc(userId), {
        'directories': FieldValue.arrayUnion([docRef.id]),
      });

      // 4. Add Selected Profiles as Members and update their User Docs
      for (final profile in selectedProfiles) {
        final memberUserId = profile.userId;
        if (memberUserId == null) continue;

        final memberRef = docRef.collection('members').doc(memberUserId);
        batch.set(
          memberRef,
          DirectoryMember(
            userId: memberUserId,
            role: 'member',
            joinedAt: now,
          ).toFirestore(),
        );

        // Update member's User Doc directories list
        batch.update(_db.collection('users').doc(memberUserId), {
          'directories': FieldValue.arrayUnion([docRef.id]),
        });
      }

      // commit batch
      await batch.commit();

      // Clear selections
      selectedProfileIds.clear();
      selectedProfiles.clear();

      // Refresh list
      fetchDirectories();
      Get.back(); // Close SelectContactsScreen or CreateScreen
      if (Get.currentRoute.contains('CreateDirectoryScreen')) {
        Get.back(); // Pop again if we were in the create screen
      }
      Get.back();

      Get.snackbar('Success', 'Directory created successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to create directory: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // member ids for showing badges
  RxList<String> memberIds = <String>[].obs;

  // fetch directories
  Future<void> fetchDirectories() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    try {
      isLoading.value = true;

      // 1. Fetch user doc to get their directory IDs
      final userDoc = await _db.collection('users').doc(userId).get();
      final directoryIds = List<String>.from(
        userDoc.data()?['directories'] ?? [],
      );

      if (directoryIds.isEmpty) {
        directories.clear();
        return;
      }

      // 2. Get last sync time for incremental fetching
      final lastSyncTime = LocalStorageService().getLastDirectoriesSyncTime();

      // 3. Fetch directory details for these IDs
      // Firestore 'whereIn' is limited to 30 items.
      // For more, we'd need to chunk the requests.
      Query query = _db
          .collection('directories')
          .where(FieldPath.documentId, whereIn: directoryIds);

      // If we have a last sync time, filter by modifiedAt
      if (lastSyncTime != null) {
        // query = query.where('modifiedAt', isGreaterThan: Timestamp.fromDate(lastSyncTime));
      }

      final snapshot = await query.get();

      // i want all members doc ids
      List<String> memberIdsList = [];
      for (var item in snapshot.docs) {
        final memberSnapshot = await _db
            .collection('directories')
            .doc(item.id)
            .collection('members')
            .orderBy('role', descending: false)
            .get();
        memberIdsList.addAll(memberSnapshot.docs.map((doc) => doc.id).toList());
      }
      log("memberIds: ${memberIdsList.toString()}");
      memberIds.assignAll(memberIdsList);
      final fetchedDirs = snapshot.docs
          .map((doc) => DirectoryModel.fromFirestore(doc))
          .toList();

      // If this is an incremental fetch, merge with existing list
      if (lastSyncTime != null) {
        // Merge new/updated directories with existing list
        final existingIds = directories.map((d) => d.id).toSet();
        for (var dir in fetchedDirs) {
          if (existingIds.contains(dir.id)) {
            // Update existing
            final index = directories.indexWhere((d) => d.id == dir.id);
            if (index != -1) {
              directories[index] = dir;
            }
          } else {
            // Add new
            directories.add(dir);
          }
        }
      } else {
        // Full fetch - replace all
        directories.assignAll(fetchedDirs);
      }

      // Store current sync time
      LocalStorageService().storeLastDirectoriesSyncTime(time: DateTime.now());

      // Save directories to local DB
      if (fetchedDirs.isNotEmpty) {
        try {
          log('Saving ${fetchedDirs.length} directories to local DB');
          await DatabaseHelper.instance.mergeDirectories(fetchedDirs);
          log('✅ Directories saved to local DB successfully');
        } catch (e, stackTrace) {
          log("❌ Error saving directories to local DB: $e");
          log("Stack trace: $stackTrace");
        }
      }
    } catch (e) {
      log("Error fetching directories: $e");
      // Fallback or show error
    } finally {
      isLoading.value = false;
    }
  }

  // --- Member & Profile Logic ---

  RxList<DirectoryMember> currentDirectoryMembers = <DirectoryMember>[].obs;
  RxList<UserProfileModel> currentMemberProfiles = <UserProfileModel>[].obs;
  Rx<UserProfileModel?> myDirectoryProfile = Rx<UserProfileModel?>(null);
  RxBool isLoadingMembers = false.obs;

  // Search Logic - Separate from NetworkController
  RxString directorySearchQuery = ''.obs;
  RxList<UserProfileModel> get filteredMemberProfiles {
    if (directorySearchQuery.isEmpty) return currentMemberProfiles;
    return currentMemberProfiles
        .where((profile) {
          final name =
              "${profile.personalInfo?.firstName} ${profile.personalInfo?.lastName}"
                  .toLowerCase();
          return name.contains(directorySearchQuery.value.toLowerCase().trim());
        })
        .toList()
        .obs;
  }

  DirectoryMember? getMemberByUserId(String userId) {
    return currentDirectoryMembers.firstWhereOrNull((m) => m.userId == userId);
  }

  bool isDialogueShown = false;
  Future<void> fetchDirectoryMembers(String directoryId) async {
    try {
      directorySearchQuery.value = ''; // Reset search
      final myUid = _auth.currentUser?.uid;
      filteredMemberProfiles.clear();

      // STEP 1: Load from local DB first (instant UI)
      final localMembers = await DatabaseHelper.instance.getDirectoryMembers(
        directoryId,
      );

      bool hasLocalData = localMembers.isNotEmpty;

      if (hasLocalData) {
        log(
          "Loading ${localMembers.length} members from local DB for directory $directoryId",
        );
        final localProfiles = <UserProfileModel>[];
        for (var member in localMembers) {
          // Use the global priority logic (P2P > Directory > Default)
          UserProfileModel? profile = await getEffectiveProfile(
            member.userId,
            directoryId: directoryId,
          );

          if (profile != null) {
            profile.userId = member.userId;

            localProfiles.add(profile);

            // Set my directory profile if this is me
            if (member.userId == myUid) {
              myDirectoryProfile.value = profile;
            }
          } else {
            // Create a dummy profile if not found locally to avoid index mismatch
            localProfiles.add(
              UserProfileModel(userId: member.userId)
                ..personalInfo = PersonalInfo(firstName: "User", mobile: []),
            );
          }
        }

        currentDirectoryMembers.assignAll(localMembers);
        currentMemberProfiles.assignAll(localProfiles);

        // Sort local data immediately
        _sortDirectoryMembers();
      }

      // STEP 2: Show loading dialog only if no local data
      final isDialogueShown = !hasLocalData;
      if (isDialogueShown) {
        isLoadingMembers.value = true;
        showLoadingDialogue();
      }

      // Get last sync time for incremental fetching
      final lastSyncTime = LocalStorageService()
          .getLastDirectoryMembersSyncTime(directoryId);

      // Fetch members from Firestore
      Query query = _db
          .collection('directories')
          .doc(directoryId)
          .collection('members');

      // If we have a last sync time, filter by modifiedAt to fetch only changes
      if (lastSyncTime != null) {
        query = query.where(
          'modifiedAt',
          isGreaterThan: Timestamp.fromDate(lastSyncTime),
        );
      }

      final membersSnapshot = await query.get();

      if (membersSnapshot.docs.isEmpty) {
        log("No remote changes for directory members of $directoryId");
        if (!hasLocalData) Get.back(); // Close loading dialog if it was shown
        return;
      }

      final remoteMembers = <DirectoryMember>[];
      final remoteProfiles = <UserProfileModel>[];

      // Parallelize profile fetching for remote members
      final futures = membersSnapshot.docs.map((doc) async {
        final data = doc.data() as Map<String, dynamic>?;
        if (data == null) return null;

        final uid = doc.id;
        final roleValue = data['role'];
        String role = 'member';
        if (roleValue == 1) {
          role = 'admin';
        } else if (roleValue == 3) {
          role = 'view_only';
        }

        final selectedProfileId = data['selectedProfileId'] as String?;
        final joinedAt = (data['joinedAt'] as Timestamp?)?.toDate();
        final modifiedAt = (data['modifiedAt'] as Timestamp?)?.toDate();

        final member = DirectoryMember(
          userId: uid,
          role: role,
          selectedProfileId: selectedProfileId,
          joinedAt: joinedAt,
          modifiedAt: modifiedAt,
        );

        // Fetch the effective profile for this member using the global priority logic
        UserProfileModel? profile = await getEffectiveProfile(
          uid,
          directoryId: directoryId,
        );

        if (profile != null) {
          profile.userId = uid;
          if (uid == myUid) {
            myDirectoryProfile.value = profile;
          }
          return {'member': member, 'profile': profile};
        }
        return null;
      }).toList();

      final results = await Future.wait(futures);

      for (var result in results) {
        if (result != null) {
          remoteMembers.add(result['member'] as DirectoryMember);
          remoteProfiles.add(result['profile'] as UserProfileModel);
        }
      }

      //  STEP 3: Merge remote changes into current lists
      for (int i = 0; i < remoteMembers.length; i++) {
        final remoteMember = remoteMembers[i];
        final remoteProfile = remoteProfiles[i];

        final existingIndex = currentDirectoryMembers.indexWhere(
          (m) => m.userId == remoteMember.userId,
        );
        if (existingIndex != -1) {
          currentDirectoryMembers[existingIndex] = remoteMember;
          currentMemberProfiles[existingIndex] = remoteProfile;
        } else {
          currentDirectoryMembers.add(remoteMember);
          currentMemberProfiles.add(remoteProfile);
        }
      }

      // Sort everything after merging
      _sortDirectoryMembers();

      // Store current sync time
      LocalStorageService().storeLastDirectoryMembersSyncTime(
        directoryId: directoryId,
        time: DateTime.now(),
      );

      // Save directory members to local DB
      if (remoteMembers.isNotEmpty) {
        try {
          await DatabaseHelper.instance.mergeDirectoryMembers(
            directoryId,
            remoteMembers,
          );
          log('✅ Saved ${remoteMembers.length} updated members to local DB');

          // Also save profiles locally
          await DatabaseHelper.instance.saveProfiles(remoteProfiles);
        } catch (e) {
          log("❌ Error saving directory members to local DB: $e");
        }
      }

      if (isDialogueShown) Get.back(); // Close loading dialogue
    } catch (e) {
      if (isDialogueShown) Get.back();

      log("Error fetching directory members: $e");
    } finally {
      isLoadingMembers.value = false;
      if (isDialogueShown) Get.back();
    }
  }

  void _sortDirectoryMembers() {
    final myUid = _auth.currentUser?.uid;
    if (currentDirectoryMembers.isEmpty) return;

    // Create a list of indices to sort
    final indices = List.generate(currentDirectoryMembers.length, (i) => i);

    indices.sort((a, b) {
      final memberA = currentDirectoryMembers[a];
      final memberB = currentDirectoryMembers[b];
      final profileA = currentMemberProfiles[a];
      final profileB = currentMemberProfiles[b];

      // 1. Current user always comes first
      final isCurrentUserA = memberA.userId == myUid;
      final isCurrentUserB = memberB.userId == myUid;
      if (isCurrentUserA && !isCurrentUserB) return -1;
      if (!isCurrentUserA && isCurrentUserB) return 1;

      // 2. Sort by role: admin > view_only > member
      final roleOrderA = _getRolePriority(memberA.role);
      final roleOrderB = _getRolePriority(memberB.role);
      if (roleOrderA != roleOrderB) return roleOrderA.compareTo(roleOrderB);

      // 3. Alphabetical sort
      final nameA = (profileA.personalInfo?.firstName ?? "").toLowerCase();
      final nameB = (profileB.personalInfo?.firstName ?? "").toLowerCase();
      return nameA.compareTo(nameB);
    });

    // Reorder observables based on sorted indices
    final sortedMembers = indices
        .map((i) => currentDirectoryMembers[i])
        .toList();
    final sortedProfiles = indices
        .map((i) => currentMemberProfiles[i])
        .toList();

    currentDirectoryMembers.assignAll(sortedMembers);
    currentMemberProfiles.assignAll(sortedProfiles);
  }

  int _getRolePriority(String role) {
    switch (role) {
      case 'admin':
        return 0;
      case 'member':
        return 1;
      case 'view_only':
        return 2;
      default:
        return 3;
    }
  }

  Future<void> setDirectoryProfile(String directoryId, String profileId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    try {
      await _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .doc(userId)
          .update({
            'selectedProfileId': profileId,
            'modifiedAt': FieldValue.serverTimestamp(),
          });

      // Also update directory modifiedAt
      await _db.collection('directories').doc(directoryId).update({
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      // Refresh
      fetchDirectoryMembers(directoryId);
      Get.snackbar("Success", "Profile updated for this directory");
    } catch (e) {
      Get.snackbar("Error", "Failed to update profile: $e");
    }
  }

  // Fetch my available profiles
  Future<List<UserProfileModel>> fetchMyProfiles() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('profiles')
          .get();
      return snapshot.docs
          .map((doc) => UserProfileModel.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Profile Mapping Logic
  Future<UserProfileModel?> getEffectiveProfile(
    String targetUserId, {
    String? directoryId,
  }) async {
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return null;

    // 1. Check Profile-to-Profile Mapping (Highest Priority)
    // I (viewer) am viewing targetUserId.
    // Check if targetUserId has assigned a special profile for me.
    // Path: users/{targetUserId}/connections/{myUid}/special_profile_id
    final p2pProfileId = await _checkP2PMapping(targetUserId, myUid);
    if (p2pProfileId != null) {
      return _fetchProfile(targetUserId, p2pProfileId);
    }

    // 2. Directory Profile (Second Priority)
    if (directoryId != null) {
      final dirProfileId = await _checkDirectoryProfile(
        directoryId,
        targetUserId,
      );
      if (dirProfileId != null) {
        return _fetchProfile(targetUserId, dirProfileId);
      }
    }

    // 3. Default Profile (Last Priority)
    return _fetchPrimaryProfile(targetUserId);
  }

  // Set a P2P profile: "I (userId) want targetUser to see my profileId"
  // Stores in My connections doc for that user.
  Future<void> setP2PProfile(String targetUserId, String profileId) async {
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return;

    try {
      // Update the connection document
      await _db
          .collection('users')
          .doc(myUid)
          .collection('connections')
          .doc(targetUserId)
          .update({
            'special_profile_id': profileId,
            'modifiedAt': FieldValue.serverTimestamp(),
          });

      await _db
          .collection('users')
          .doc(targetUserId)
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

  Future<String?> _checkP2PMapping(String targetUserId, String myUid) async {
    try {
      // 1. Check Local DB
      final dbHelper = DatabaseHelper.instance;
      final localConn = await dbHelper.getConnection(targetUserId, myUid);
      if (localConn != null && localConn['special_profile_id'] != null) {
        return localConn['special_profile_id'] as String;
      }

      // 2. Fetch from Firestore
      final doc = await _db
          .collection('users')
          .doc(myUid) // The viewer (me)
          .collection('connections')
          .doc(targetUserId) // The person whose profile we are viewing
          .get();

      if (doc.exists) {
        return doc.data()?['view_special_profile_id'];
      }
    } catch (e) {
      log("Error checking P2P mapping: $e");
    }
    return null;
  }

  /// Get the associated card name for a member
  /// Returns the card name of the assigned profile, or default profile name if none assigned
  Future<String> getAssociatedCardName(String targetUserId) async {
    try {
      final myUid = _auth.currentUser?.uid;
      if (myUid == null) return 'Default Card';

      // 1. Check if P2P profile is assigned
      final p2pProfileId = await _checkP2PMapping(myUid, targetUserId);
      if (p2pProfileId != null && p2pProfileId.isNotEmpty) {
        final profile = await _fetchProfile(myUid, p2pProfileId);
        if (profile?.cardName != null && profile!.cardName.isNotEmpty) {
          return profile.cardName;
        }
      }

      // 2. Check if directory profile is assigned (if viewing from directory)
      // This would require context of which directory we're viewing from
      // For now, we'll skip this and go to default

      // 3. Return default profile name
      final defaultProfile = await _fetchPrimaryProfile(myUid);
      if (defaultProfile?.cardName != null &&
          defaultProfile!.cardName.isNotEmpty) {
        return defaultProfile.cardName;
      }

      return 'Default Card';
    } catch (e) {
      log("Error getting associated card name: $e");
      return 'Default Card';
    }
  }

  Future<String?> _checkDirectoryProfile(String dirId, String targetUid) async {
    try {
      // 1. Check Local DB
      final member = await DatabaseHelper.instance.getDirectoryMember(
        dirId,
        targetUid,
      );
      if (member != null && member.selectedProfileId != null) {
        return member.selectedProfileId;
      }

      // 2. Fetch from Firestore
      final doc = await _db
          .collection('directories')
          .doc(dirId)
          .collection('members')
          .doc(targetUid)
          .get();

      if (doc.exists) {
        return doc.data()?['selectedProfileId'];
      }
    } catch (e) {
      log("Error checking Directory profile: $e");
    }
    return null;
  }

  Future<UserProfileModel?> _fetchProfile(
    String userId,
    String profileId,
  ) async {
    try {
      // 1. Check Local DB first
      final localProfile = await DatabaseHelper.instance.getProfile(
        userId,
        profileId,
      );
      if (localProfile != null) return localProfile;

      // 2. Fetch from Firestore if not found locally
      final doc = await _db
          .collection('users')
          .doc(userId)
          .collection('profiles')
          .doc(profileId)
          .get();

      if (doc.exists && doc.data() != null) {
        final profile = UserProfileModel.fromFirestore(doc.data()!);

        // Cache locally? For now just return
        return profile;
      }
    } catch (e) {
      log("Error fetching profile: $e");
    }
    return null;
  }

  // fetch primary profile
  Future<UserProfileModel?> _fetchPrimaryProfile(String userId) async {
    try {
      // 1. Check Local DB
      final localPrimary = await DatabaseHelper.instance.getPrimaryProfile(
        userId,
      );

      if (localPrimary != null) return localPrimary;

      // 2. Fetch from Firestore
      final profilesQuery = await _db
          .collection('users')
          .doc(userId)
          .collection('profiles')
          .where('isPrimary', isEqualTo: 1)
          .limit(1)
          .get();

      if (profilesQuery.docs.isNotEmpty) {
        var profile = UserProfileModel.fromFirestore(
          profilesQuery.docs.first.data(),
        );
        log("hey bro here is profile is primary ? ${profile.isPrimary}");
        profile.isPrimary = true;
        return profile;
      }
    } catch (e) {
      log("Error fetching primary profile: $e");
    }
    return null;
  }

  // selected profile id for create directory
  RxList<String> selectedProfileIds = <String>[].obs;
  RxList<UserProfileModel> selectedProfiles = <UserProfileModel>[].obs;

  void addProfileId(String profileId, UserProfileModel profile) {
    selectedProfileIds.add(profileId);
    selectedProfiles.add(profile);
  }

  void removeProfileId(String profileId, UserProfileModel profile) {
    selectedProfileIds.remove(profileId);
    selectedProfiles.removeWhere(
      (element) => element.profileId == profile.profileId,
    );
  }

  // delete dir if user is admin
  Future<void> deleteDirectory(String directoryId) async {
    try {
      showLoadingDialogue();

      final members = await _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .get();

      // Find ALL users whose directories array contains directoryId
      final usersWithDirSnapshot = await _db
          .collection('users')
          .where('directories', arrayContains: directoryId)
          .get();

      // Remove directoryId from each user's directories array
      for (var userDoc in usersWithDirSnapshot.docs) {
        await userDoc.reference.update({
          'directories': FieldValue.arrayRemove([directoryId]),
          'modifiedAt': FieldValue.serverTimestamp(),
        });
      }

      // batch
      final batch = _db.batch();

      for (final doc in members.docs) {
        batch.delete(doc.reference);
      }
      // delete all activities
      final activities = await _db
          .collection('directories')
          .doc(directoryId)
          .collection('activities')
          .get();
      // delete one by one to remove collection
      for (final doc in activities.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      await _db.collection('directories').doc(directoryId).delete();
      await fetchDirectories();
      Get.back();
      Get.back();

      Get.closeAllSnackbars();
      Get.snackbar("Success", "Directory deleted successfully");
    } catch (e) {
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar("Error", "Failed to delete directory");
    }
  }

  // exit group
  Future<void> exitDirectory(String directoryId, {bool isAdmin = false}) async {
    final userId = _auth.currentUser!.uid;

    try {
      // 1. Log Activity
      // Try to get my name from local profile if available
      String myName = "Member";
      if (myDirectoryProfile.value != null) {
        myName = "${myDirectoryProfile.value!.personalInfo?.firstName}";
      }

      await logActivity(
        directoryId: directoryId,
        type: 'exit_directory',
        targetUserId: userId,
        targetUserName: myName,
      );

      // 2. Check if I am the last member
      final membersQuery = await _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .get();

      if (membersQuery.docs.length <= 1) {
        // Last member leaving -> Delete Directory
        await deleteDirectory(directoryId);
        Get.back();
        Get.snackbar("Success", "You have left the directory");
        return; // deleteDirectory handles navigation
      }

      // 3. If I am Admin, ensure there is another admin
      if (isAdmin) {
        // Fetch current admins from directory doc to be sure
        final dirDoc = await _db
            .collection('directories')
            .doc(directoryId)
            .get();
        final List<dynamic> admins = dirDoc.data()?['admins'] ?? [];

        if (admins.length <= 1 && admins.contains(userId)) {
          // I am the only admin. Promote someone else (the oldest member who isn't me).
          // We have membersQuery from step 2.
          // Sort by joinedAt? Or just pick the first one distinct from me.
          // Firestore order might be arbitrary unless we sort.
          // Let's pick the first one that is NOT me.
          final otherMemberDoc = membersQuery.docs.firstWhere(
            (doc) => doc.id != userId && doc.data()['role'] != 3,
          );
          await makeAdmin(directoryId, otherMemberDoc.id);
          Get.back();
        }

        // Remove ME from admins array
        await _db.collection('directories').doc(directoryId).update({
          'admins': FieldValue.arrayRemove([userId]),
          'modifiedAt': FieldValue.serverTimestamp(),
        });
      }

      // 4. Remove My Member Doc & Links
      // We can replicate removeMember logic here to avoid UI side effects of the public method
      final batch = _db.batch();

      // Delete member doc
      batch.delete(
        _db
            .collection('directories')
            .doc(directoryId)
            .collection('members')
            .doc(userId),
      );

      // Remove from User's list (Normal member) or Directory's viewOnly list (ViewOnly)
      // We need to know my role.
      final myMemberDoc = membersQuery.docs.firstWhereOrNull(
        (d) => d.id == userId,
      );
      final isViewOnly = (myMemberDoc?.data()['role'] == 3);

      if (isViewOnly) {
        batch.update(_db.collection('directories').doc(directoryId), {
          'viewOnlyMemberIds': FieldValue.arrayRemove([userId]),
          'modifiedAt': FieldValue.serverTimestamp(),
        });
      }

      // Decrement count
      batch.update(_db.collection('directories').doc(directoryId), {
        'memberCount': FieldValue.increment(-1),
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      // Refresh & Navigate
      await fetchDirectories();
      Get.back(); // Back from DirectoryScreen
      Get.back(); // Back from wherever? Usually just one back is enough if we are ON the screen.

      Get.snackbar("Success", "You have left the directory");
    } catch (e) {
      Get.snackbar("Error", "Failed to exit directory: $e");
    }
  }

  // make admin
  Future<void> makeAdmin(String directoryId, String userId) async {
    try {
      showLoadingDialogue();
      final batch = _db.batch();

      // 1. Update member doc role to 1 (Admin)
      final memberRef = _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .doc(userId);
      batch.update(memberRef, {
        'role': 1,
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      // 2. Add to directory admins array and update modifiedAt
      final dirRef = _db.collection('directories').doc(directoryId);
      batch.update(dirRef, {
        'admins': FieldValue.arrayUnion([userId]),
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      // Log Activity
      final targetMember = currentMemberProfiles.firstWhereOrNull(
        (p) => p.userId == userId,
      );
      final targetName =
          targetMember?.personalInfo?.firstName ??
          "Unknown"; // Ideally fetch or pass name

      await logActivity(
        directoryId: directoryId,
        type: 'make_admin',
        targetUserId: userId,
        targetUserName: targetName,
      );
      Get.back(); // Close loading
      Get.closeAllSnackbars();
      Get.snackbar("Success", "Member promoted to Admin");
      // Refresh members list
      fetchDirectoryMembers(directoryId);
    } catch (e) {
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar("Error", "Failed to promote member: $e");
    }
  }

  // remove admin
  Future<void> removeAdmin(String directoryId, String userId) async {
    // Prevent removing self
    if (userId == _auth.currentUser?.uid) {
      Get.snackbar("Error", "You cannot remove yourself as admin");
      return;
    }

    try {
      showLoadingDialogue();
      final batch = _db.batch();

      // 1. Update member doc role to 2 (Member)
      final memberRef = _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .doc(userId);
      batch.update(memberRef, {
        'role': 2,
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      // 2. Remove from directory admins array and update modifiedAt
      final dirRef = _db.collection('directories').doc(directoryId);
      batch.update(dirRef, {
        'admins': FieldValue.arrayRemove([userId]),
        'modifiedAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();

      // Log Activity
      final targetMember = currentMemberProfiles.firstWhereOrNull(
        (p) => p.userId == userId,
      );
      final targetName =
          targetMember?.personalInfo?.firstName ??
          "Unknown"; // Ideally fetch or pass name

      await logActivity(
        directoryId: directoryId,
        type: 'remove_admin',
        targetUserId: userId,
        targetUserName: targetName,
      );

      // Refresh members list
      fetchDirectoryMembers(directoryId);

      Get.back(); // Close loading
      Get.closeAllSnackbars();
      Get.snackbar("Success", "Admin demoted to Member");
    } catch (e) {
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar("Error", "Failed to remove admin: $e");
    }
  }

  // log activity
  Future<void> logActivity({
    required String directoryId,
    required String type,
    required String targetUserId,
    required String targetUserName,
  }) async {
    try {
      final activity = ActivityModel(
        directoryId: directoryId,
        type: type,
        actorId: _auth.currentUser!.uid,
        targetUserId: targetUserId,
        targetUserName: targetUserName,
      );
      await _db
          .collection('directories')
          .doc(directoryId)
          .collection('activities')
          .add(activity.toFirestore());
    } catch (e) {
      log("Error logging activity: $e");
    }
  }

  // add members
  Future<void> addMembers(String directoryId, {bool isViewOnly = false}) async {
    try {
      showLoadingDialogue();
      final batch = _db.batch();
      final now = DateTime.now();

      for (final profile in selectedProfiles) {
        final memberUserId = profile.userId;
        if (memberUserId == null) continue;

        // Check if already a member? Firestore set merge would handle overwrite, but we want to avoid duplicates if possible.
        // For now, assuming UI filtered out existing members or we just overwrite.

        // 1. Create Member Doc
        final memberRef = _db
            .collection('directories')
            .doc(directoryId)
            .collection('members')
            .doc(memberUserId);

        final memberData = DirectoryMember(
          userId: memberUserId,
          // 3 is view_only, 2 is member
          role: isViewOnly ? 'view_only' : 'member',
          joinedAt: now,
        ).toFirestore();
        memberData['modifiedAt'] = FieldValue.serverTimestamp();
        batch.set(memberRef, memberData);

        // 2. Handle Directory Link in User Doc
        if (isViewOnly) {
          // View-only: Add to directory's viewOnlyMemberIds
          batch.update(_db.collection('directories').doc(directoryId), {
            'viewOnlyMemberIds': FieldValue.arrayUnion([memberUserId]),
            'modifiedAt': FieldValue.serverTimestamp(),
          });
          // DO NOT add to user's directories list
        } else {
          // Normal member: Add to user's directories list
          batch.update(_db.collection('users').doc(memberUserId), {
            'directories': FieldValue.arrayUnion([directoryId]),
            'modifiedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      // Member count increment
      // Note: We are incrementing by selectedProfiles.length.
      // Ideally we should check if they were already members to avoid double counting,
      // but simplistic approach for now as per "existing structure".
      batch.update(_db.collection('directories').doc(directoryId), {
        'memberCount': FieldValue.increment(selectedProfiles.length),
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      // Log Activities
      for (final profile in selectedProfiles) {
        if (profile.userId != null) {
          await logActivity(
            directoryId: directoryId,
            type: 'add_member',
            targetUserId: profile.userId!,
            targetUserName: profile.cardName,
          );
        }
      }

      // Cleanup
      selectedProfileIds.clear();
      selectedProfiles.clear();
      await fetchDirectoryMembers(directoryId);
      Get.back(); // Close Loading
      Get.back(); // Close SelectContacts
      Get.closeAllSnackbars();
      Get.snackbar("Success", "Members added successfully");
    } catch (e) {
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar("Error", "Failed to add members: $e");
    }
  }

  // remove member (Updated for View Only)
  Future<void> removeMember(String directoryId, String userId) async {
    try {
      showLoadingDialogue();

      // Check current role first
      final memberDoc = await _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .doc(userId)
          .get();

      if (!memberDoc.exists) {
        Get.back();
        return;
      }

      final data = memberDoc.data();
      final isViewOnly = (data?['role'] == 3); // 3 is view_only

      final isAdmin = (data?['role'] == 1);
      // delete it's id from directories array inside directory doc
      if (isAdmin) {
        // Remove from admins array
        await _db.collection('directories').doc(directoryId).update({
          'admins': FieldValue.arrayRemove([userId]),
          'modifiedAt': FieldValue.serverTimestamp(),
        });
      }

      final batch = _db.batch();

      // 1. Remove member doc
      batch.delete(memberDoc.reference);

      // 2. Cleanup references
      if (isViewOnly) {
        // Remove from viewOnlyMemberIds
        batch.update(_db.collection('directories').doc(directoryId), {
          'viewOnlyMemberIds': FieldValue.arrayRemove([userId]),
          'modifiedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Remove from user's directory list
        batch.update(_db.collection('users').doc(userId), {
          'directories': FieldValue.arrayRemove([directoryId]),
          'modifiedAt': FieldValue.serverTimestamp(),
        });
      }

      // 3. Update count
      batch.update(_db.collection('directories').doc(directoryId), {
        'memberCount': FieldValue.increment(-1),
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      // Log Activity
      // Need target name, fetch briefly or pass it
      // For simplicity, fetching name from profile if possible or just logging ID
      // We'll log ID and "Member"
      await logActivity(
        directoryId: directoryId,
        type: 'remove_member',
        targetUserId: userId,
        targetUserName: 'Member', // Ideally pass name
      );

      await fetchDirectoryMembers(directoryId);
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar("Success", "Member removed");
    } catch (e) {
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar("Error", "Failed to remove member: $e");
    }
  }

  // Make View Only
  Future<void> makeViewOnly(String directoryId, String userId) async {
    try {
      if (userId == _auth.currentUser?.uid) {
        Get.snackbar(
          "Error",
          "Cannot change your own role to View Only directly",
        );
        return;
      }
      showLoadingDialogue();
      final batch = _db.batch();

      // 1. Update Role to 3 (view_only)
      final memberRef = _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .doc(userId);
      batch.update(memberRef, {
        'role': 3,
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      // Update directory modifiedAt
      batch.update(_db.collection('directories').doc(directoryId), {
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      // 2. Remove from user's directories list (So they don't see it)
      batch.update(_db.collection('users').doc(userId), {
        'directories': FieldValue.arrayRemove([directoryId]),
      });

      // 3. Add to viewOnlyMemberIds
      batch.update(_db.collection('directories').doc(directoryId), {
        'viewOnlyMemberIds': FieldValue.arrayUnion([userId]),
      });

      await batch.commit();
      await logActivity(
        directoryId: directoryId,
        type: 'change_role_view_only',
        targetUserId: userId,
        targetUserName: 'Member',
      );

      await fetchDirectoryMembers(directoryId);
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar("Success", "Member changed to View Only");
    } catch (e) {
      Get.back();
      Get.snackbar("Error", "Failed to update role: $e");
    }
  }

  // Make Member (from View Only)
  Future<void> makeMember(String directoryId, String userId) async {
    try {
      showLoadingDialogue();
      final batch = _db.batch();

      // 1. Update Role to 2 (member)
      final memberRef = _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .doc(userId);
      batch.update(memberRef, {'role': 2});

      // 2. Add to user's directories list
      batch.update(_db.collection('users').doc(userId), {
        'directories': FieldValue.arrayUnion([directoryId]),
      });

      // 3. Remove from viewOnlyMemberIds
      batch.update(_db.collection('directories').doc(directoryId), {
        'viewOnlyMemberIds': FieldValue.arrayRemove([userId]),
      });

      await batch.commit();
      await logActivity(
        directoryId: directoryId,
        type: 'change_role_member',
        targetUserId: userId,
        targetUserName: 'Member',
      );

      await fetchDirectoryMembers(directoryId);
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar("Success", "User is now a full Member");
    } catch (e) {
      Get.back();
      Get.snackbar("Error", "Failed to update role: $e");
    }
  }

  // delete directory for me
  Future<void> deleteDirectoryForMe(String directoryId) async {
    try {
      showLoadingDialogue();
      final batch = _db.batch();
      // 1. Remove member doc
      final memberRef = _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .doc(_auth.currentUser!.uid);

      final userRef = _db.collection('users').doc(_auth.currentUser!.uid);
      batch.delete(memberRef);
      batch.update(userRef, {
        'directories': FieldValue.arrayRemove([directoryId]),
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
      // update member count
      await _db.collection('directories').doc(directoryId).update({
        'memberCount': FieldValue.increment(-1),
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      Get.back(); // Close loading
      Get.back();
      await fetchDirectories();
      Get.closeAllSnackbars();
      Get.snackbar("Success", "Directory deleted");
    } catch (e) {
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar("Error", "Failed to delete directory: $e");
    }
  }

  /// Add a single user as view_only member to a directory (from Send button)
  Future<void> addUserAsViewOnlyMember({
    required String userId,
    required String directoryId,
    required String userName,
  }) async {
    try {
      // show loading dialogue
      showLoadingDialogue();
      final batch = _db.batch();
      final now = DateTime.now();

      // 1. Create Member Doc with view_only role
      final memberRef = _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .doc(userId);

      final memberData = DirectoryMember(
        userId: userId,
        role: 'view_only',
        joinedAt: now,
      ).toFirestore();
      memberData['modifiedAt'] = FieldValue.serverTimestamp();
      batch.set(memberRef, memberData);

      // 2. Add to directory's viewOnlyMemberIds (DO NOT add to user's directories list)
      batch.update(_db.collection('directories').doc(directoryId), {
        'viewOnlyMemberIds': FieldValue.arrayUnion([userId]),
        'memberCount': FieldValue.increment(1),
        'modifiedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      // 3. Log Activity
      await logActivity(
        directoryId: directoryId,
        type: 'add_member',
        targetUserId: userId,
        targetUserName: userName,
      );

      // 4. Sync with SyncManager to update local cache
      await SyncManager().syncSpecificRecords(
        userIds: [userId],
        directoryIds: [directoryId],
      );

      // 5. Refresh directories if we are viewing them
      await fetchDirectories();

      Get.back(); // Close loading
      Get.closeAllSnackbars();
      Get.snackbar("Success", "$userName added to directory as view-only");
    } catch (e) {
      Get.back();
      Get.closeAllSnackbars();
      log("Error adding view_only member: $e");
      Get.snackbar("Error", "Failed to add to directory: $e");
    }
  }

  /// Get list of directories where current user is admin (for Send dialog)
  Future<List<DirectoryModel>> getAdminDirectories() async {
    try {
      final myUid = _auth.currentUser?.uid;
      if (myUid == null) return [];

      // Get directories from local cache first
      final localDirs = await DatabaseHelper.instance.getAllDirectories();
      if (localDirs.isEmpty) {
        // Fallback to remote if local is empty
        return directories.where((dir) => dir.admins.contains(myUid)).toList();
      }

      // Filter to only admin directories
      return localDirs.where((dir) => dir.admins.contains(myUid)).toList();
    } catch (e) {
      log("Error fetching admin directories: $e");
      return [];
    }
  }

  /// Check if user is already a member (regular or view_only) of a directory
  Future<bool> isUserMemberOfDirectory(
    String directoryId,
    String userId,
  ) async {
    try {
      // Check local DB first (faster)
      final member = await DatabaseHelper.instance.getDirectoryMember(
        directoryId,
        userId,
      );
      if (member != null) {
        return true;
      }

      // Fallback to Firestore if not found locally
      final memberDoc = await _db
          .collection('directories')
          .doc(directoryId)
          .collection('members')
          .doc(userId)
          .get();

      return memberDoc.exists;
    } catch (e) {
      log("Error checking membership: $e");
      return false;
    }
  }
}
