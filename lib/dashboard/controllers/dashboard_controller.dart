import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../core/services/local_storage_service.dart';
import '../../network/services/local_db_service.dart';
import '../../profile/models/user_profile_model.dart';
import '../../utils/app_constant.dart';
import '../../widgets/loading_dialogue.dart';

class DashboardController extends GetxController {
  var currentTabIndex = 0.obs;
  RxBool isLoading = true.obs;
  RxBool canFetchProfiles = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfiles();
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  // Firebase firestore instance
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  // profiles list
  RxList<UserProfileModel> profiles = <UserProfileModel>[].obs;

  // RxMap for manage local state for is default
  RxMap<String, bool> isDefault = <String, bool>{}.obs;

  // fetch all profiles
  Future<void> fetchProfiles() async {
    try {
      isLoading.value = true;
      final userId = LocalStorageService().getUserID();
      if (userId == null) {
        return;
      }

      // Get last sync time for incremental fetching
      final lastSyncTime = LocalStorageService().getLastProfilesSyncTime();

      // Firebase collection refes
      Query query = firestore
          .collection(USERS)
          .doc(userId)
          .collection(PROFILES)
          .orderBy('isPrimary', descending: true);

      // If we have a last sync time, filter by modifiedAt

      final querySnapshot = await query.get();
      
      // If this is an incremental fetch, merge with existing list
      if (lastSyncTime != null) {
        for (var doc in querySnapshot.docs) {
          final docData = doc.data();
          if (docData == null) continue;

          log('doc.data() : : :  -- > $docData');
          final profile = UserProfileModel.fromFirestore(
            docData as Map<String, dynamic>,
          );
          profile.profileId = doc.id;
          profile.userId = userId; // Set userId for local DB storage

          // Update existing or add new
          final existingIndex = profiles.indexWhere(
            (p) => p.profileId == doc.id,
          );
          if (existingIndex != -1) {
            profiles[existingIndex] = profile;
          } else {
            profiles.add(profile);
          }
          isDefault[doc.id] = docData['isPrimary'] == 1;
        }
      } else {
        // Full fetch - replace all
        profiles.clear();
        for (var doc in querySnapshot.docs) {
          final docData = doc.data();
          if (docData == null) continue;

          log('doc.data() : : :  -- > $docData');
          final profile = UserProfileModel.fromFirestore(
            docData as Map<String, dynamic>,
          );
          profile.profileId = doc.id;
          profile.userId = userId; // Set userId for local DB storage
          profiles.add(profile);
          isDefault[doc.id] = docData['isPrimary'] == 1;
        }
      }

      // Store current sync time
      LocalStorageService().storeLastProfilesSyncTime(time: DateTime.now());

      // Save profiles to local DB
      if (profiles.isNotEmpty) {
        try {
          log('Attempting to save ${profiles.length} profiles to local DB');
          for (var p in profiles) {
            log('Profile: id=${p.profileId}, userId=${p.userId}, modifiedAt=${p.modifiedAt}');
          }
          await DatabaseHelper.instance.mergeProfiles(userId, profiles);
          log('✅ Profiles saved to local DB successfully: ${profiles.length}');
        } catch (e, stackTrace) {
          log("❌ Error saving profiles to local DB: ${e.toString()}");
          log("Stack trace: $stackTrace");
        }
      } else {
        log('⚠️ No profiles to save to local DB');
      }
    } catch (e) {
      log("error (fetchProfiles) : : :  -- > ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  // set default profile
  Future<void> setDefaultProfile(String profileId) async {
    try {
      showLoadingDialogue();
      final userId = LocalStorageService().getUserID();
      final defaultProfileId = LocalStorageService().getDefaultProfileId();
      log('defaultProfileId : : :  -- > $defaultProfileId');
      bool hasDefaultProfile = defaultProfileId != null;
      if (userId == null) {
        return;
      }

      // set default profile
      final profileRef = firestore
          .collection(USERS)
          .doc(userId)
          .collection(PROFILES)
          .doc(profileId);
      await profileRef.update({
        'isPrimary': 1,
        'modifiedAt': FieldValue.serverTimestamp(),
      });
      if (hasDefaultProfile) {
        final profileRef2 = firestore
            .collection(USERS)
            .doc(userId)
            .collection(PROFILES)
            .doc(defaultProfileId);
        await profileRef2.update({
          'isPrimary': 0,
          'modifiedAt': FieldValue.serverTimestamp(),
        });
      }

      LocalStorageService().storeDefaultProfileId(profileId: profileId);

      isDefault[profileId] = true;
      if (hasDefaultProfile) {
        isDefault[defaultProfileId] = false;
      }
      canFetchProfiles.value = true;
      isCurrentSetAsDefault.value = true;
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar('Success', 'Profile set as default');
    } catch (e) {
      log("error (setDefaultProfile) : : :  -- > ${e.toString()}");
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar('Error', 'Failed to set default profile');
    }
  }

  // delete profile
  Future<void> deleteProfile(String profileId) async {
    try {
      showLoadingDialogue();
      final userId = LocalStorageService().getUserID();
      if (userId == null) {
        return;
      }

      // delete profile
      final profileRef = firestore
          .collection(USERS)
          .doc(userId)
          .collection(PROFILES)
          .doc(profileId);
      await profileRef.delete();
      profiles.removeWhere((element) => element.profileId == profileId);

      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar('Success', 'Profile deleted');
    } catch (e) {
      log("error (deleteProfile) : : :  -- > ${e.toString()}");
      Get.back();
      Get.closeAllSnackbars();
      Get.snackbar('Error', 'Failed to delete profile');
    }
  }

  // this will help for update ui when profile is updated
  Rx<UserProfileModel> profile = Rx<UserProfileModel>(UserProfileModel());

  // after update profile changes is fill in our reactive state var 'profile'
  void setProfile(UserProfileModel profile) {
    this.profile.value = profile;
  }

  // is current profile set as default
  RxBool isCurrentSetAsDefault = false.obs;
}
