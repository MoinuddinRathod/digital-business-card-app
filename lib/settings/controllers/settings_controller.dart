import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/local_storage_service.dart';
import '../../network/services/local_db_service.dart';
import '../../contact_sync/presentation/controllers/contact_sync_controller.dart';
import '../../widgets/app_snackbars.dart';

class SettingsController extends GetxController {
  // Observables
  final Rx<bool> contactSyncEnabled = false.obs;
  final Rx<bool> notificationsEnabled = true.obs;
  final Rx<bool> darkThemeEnabled = false.obs;
  final Rx<bool> isSyncing = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initContactSyncState();
  }

  /// Initialize contact sync state based on permission and stored flag
  /// On first app load (onboarding), if user grants permission, turn sync ON
  Future<void> _initContactSyncState() async {
    try {
      // Check if this is first time checking (onboarding)
      final hasCheckedBefore =
          LocalStorageService().getSyncContactsFlag() ||
          LocalStorageService().storage.read('contact_sync_checked') == true;

      // Check if user has granted permission for contacts
      bool hasPermission = await FlutterContacts.requestPermission(
        readonly: true,
      );

      // On first time (onboarding): if permission granted -> turn sync ON, else OFF
      if (!hasCheckedBefore) {
        LocalStorageService().storage.write('contact_sync_checked', true);
        contactSyncEnabled.value = hasPermission;
        LocalStorageService().storeSyncContactsFlag(flag: hasPermission);
      } else {
        // After onboarding: respect stored flag
        if (hasPermission) {
          final stored = LocalStorageService().getSyncContactsFlag();
          contactSyncEnabled.value = stored;
        } else {
          contactSyncEnabled.value = false;
        }
      }
    } catch (e) {
      Get.log('Error initializing contact sync state: $e');
      contactSyncEnabled.value = false;
    }
  }

  /// Handle contact sync toggle
  Future<void> handleContactSyncToggle(bool value) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      AppSnackbars.showError(message: 'Please login to manage contact syncing');
      contactSyncEnabled.value = false;
      return;
    }

    if (!value) {
      // Turn OFF: delete local contacts and update flags
      await _turnOffContactSync(user.uid);
      return;
    }

    // Turn ON: request permission (if denied) and trigger sync
    await _turnOnContactSync(user.uid);
  }

  /// Turn off contact sync: delete contacts, update flags
  Future<void> _turnOffContactSync(String userId) async {
    try {
      // Delete local contacts
      try {
        await DatabaseHelper.instance.deleteAllContacts();
      } catch (e) {
        Get.log('Failed to delete contacts: $e');
      }

      // Update Firestore flag
      try {
        await FirebaseFirestore.instance.collection('users').doc(userId).update(
          {'is_contact_synced': false},
        );
      } catch (e) {
        Get.log('Failed to update remote is_contact_synced flag: $e');
      }

      // Update local storage flag
      LocalStorageService().storeSyncContactsFlag(flag: false);
      contactSyncEnabled.value = false;

      // Show success toast with white background (same design as sync completed)
      AppSnackbars.showSuccess(
        message: 'Contact syncing turned off',
        withCheckmark: true,
      );
    } catch (e) {
      Get.log('Error turning off contact sync: $e');
      AppSnackbars.showError(message: 'Failed to turn off contact sync');
    }
  }

  /// Turn on contact sync: request permission if needed, trigger sync
  Future<void> _turnOnContactSync(String userId) async {
    try {
      // Request permission (re-request if previously denied)
      final permissionGranted = await FlutterContacts.requestPermission(
        readonly: true,
      );

      if (!permissionGranted) {
        AppSnackbars.showWarning(
          message: 'Permission required to sync contacts',
        );
        contactSyncEnabled.value = false;
        LocalStorageService().storeSyncContactsFlag(flag: false);
        return;
      }

      // Update UI immediately
      contactSyncEnabled.value = true;

      // Trigger background sync
      await ContactSyncController().triggerSync(isUserWantToSync: true);

      // Update local and remote flags
      LocalStorageService().storeSyncContactsFlag(flag: true);
      try {
        await FirebaseFirestore.instance.collection('users').doc(userId).update(
          {'is_contact_synced': true},
        );
      } catch (e) {
        Get.log('Failed to set remote is_contact_synced: $e');
      }
    } catch (e) {
      Get.log('Error turning on contact sync: $e');
      AppSnackbars.showError(message: 'Failed to sync contacts');
      contactSyncEnabled.value = false;
    }
  }
}
