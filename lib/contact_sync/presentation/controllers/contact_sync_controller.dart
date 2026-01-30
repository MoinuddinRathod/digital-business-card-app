import 'dart:isolate';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:digital_b_card_demo/contact_sync/contact_sync_isolate.dart';

import '../../../network/services/local_db_service.dart';
import '../../../widgets/app_snackbars.dart';

class ContactSyncController extends GetxController {
  final _storage = GetStorage();
  final String _syncKey = 'is_contacts_synced';

  /// Triggers the contact sync process.
  /// Should be called after successful login/registration for new users.
  Future<void> triggerSync({bool isUserWantToSync = false}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Get.log("ContactSync: No user logged in. Aborting sync.");
      return;
    }

    // 1. Remote Check (Idempotency)
    // Check if user document already has 'is_contact_synced' = true
    try {
      final docSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (docSnap.exists) {
        final data = docSnap.data();
        if (data != null &&
            data['is_contact_synced'] == true &&
            !isUserWantToSync) {
          Get.log("ContactSync: Already synced (verified from DB). Skipping.");
          // Update local cache too
          String userSyncKey = '${_syncKey}_${user.uid}';
          _storage.write(userSyncKey, true);
          return;
        }
      }
    } catch (e) {
      Get.log("ContactSync: Error checking remote status: $e");
      // Continue safely? Or retry?
      // Safe to continue as the repository logic is now idempotent (deduplication).
    }

    // 2. Local Check (Fast)
    // Use user-specific key to avoid cross-user sync status conflict
    String userSyncKey = '${_syncKey}_${user.uid}';

    if (_storage.read(userSyncKey) == true && !isUserWantToSync) {
      Get.log("ContactSync: Contacts already synced (local). Skipping.");
      return;
    }

    // 3. Request Permissions
    bool permissionGranted = await FlutterContacts.requestPermission(
      readonly: true,
    );
    if (!permissionGranted) {
      Get.log("ContactSync: Contact permission denied.");
      return;
    }

    // 4. Start Background Isolate
    try {
      Get.log("ContactSync: Spawning background isolate...");

      final rootToken = RootIsolateToken.instance!;
      await DatabaseHelper.instance.deleteAllContacts();

      // Create a ReceivePort to listen for completion messages from isolate
      final ReceivePort receivePort = ReceivePort();

      await Isolate.spawn(ContactSyncIsolate.startSync, [
        rootToken,
        user.uid,
        receivePort.sendPort,
      ]);

      // Listen for completion message from isolate
      receivePort.listen((message) {
        if (message is String && message == 'sync_complete') {
          Get.closeAllSnackbars();
          AppSnackbars.showSuccess(
            message: 'Contact syncing completed successfully',
            withCheckmark: true,
          );
          Get.log("ContactSync: Completion notification received");
          receivePort.close();
        }
      });

      // Mark as synced locally.
      // Remote flag is updated by the repository in the isolate.
      String userSyncKey = '${_syncKey}_${user.uid}';
      _storage.write(userSyncKey, true);
    } catch (e) {
      Get.log("ContactSync: Failed to spawn isolate: $e");
    }
  }
}
