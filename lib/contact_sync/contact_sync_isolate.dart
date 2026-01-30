import 'dart:developer';
import 'dart:isolate';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:digital_b_card_demo/contact_sync/data/repositories/contact_repository_impl.dart';
import 'package:digital_b_card_demo/contact_sync/domain/entities/contact_entity.dart';
import '../../../firebase_options.dart';

class ContactSyncIsolate {
  /// Entry point for the background isolate.
  /// [args] must contain:
  /// 0: RootIsolateToken
  /// 1: Current User ID
  /// 2: SendPort (for sending completion message back to main isolate)
  @pragma('vm:entry-point')
  static Future<void> startSync(List<dynamic> args) async {
    final RootIsolateToken rootToken = args[0] as RootIsolateToken;
    final String currentUserId = args[1] as String;
    final SendPort sendPort = args[2] as SendPort;

    // Register the background isolate with the root isolate's channel system.
    BackgroundIsolateBinaryMessenger.ensureInitialized(rootToken);

    // Initialize Firebase in this isolate
    // We need to check if Firebase is already initialized, but in a new isolate it is not.
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
    } catch (e) {
      log("Error initializing Firebase in Isolate: $e");
      return;
    }

    log("ContactSyncIsolate: Started for user $currentUserId");

    try {
      // 1. Fetch Contacts
      // Note: Permissions should have been granted in the main isolate before spawning this.
      // We assume permissions are granted.
      final contacts = await FlutterContacts.getContacts(withProperties: true);

      if (contacts.isEmpty) {
        log("ContactSyncIsolate: No contacts found on device.");
        return;
      }

      log("ContactSyncIsolate: Fetched ${contacts.length} contacts.");

      // Convert to Entities
      List<ContactEntity> entities = contacts
          .map((c) {
            // Simple logic to pick the first phone number
            String phone = '';
            if (c.phones.isNotEmpty) {
              phone = c.phones.first.number;
            }
            return ContactEntity(
              displayName: c.displayName,
              phoneNumber: phone,
            );
          })
          .where((element) => element.phoneNumber.isNotEmpty)
          .toList();

      // 2. Sync Logic (Repository)
      final repository =
          ContactRepositoryImpl(); // Initializes with default Firestore instance
      await repository.syncContacts(entities, currentUserId);
      log("ContactSyncIsolate: Sync completed successfully.");

      // Send completion message back to main isolate
      sendPort.send('sync_complete');
    } catch (e, stack) {
      log("ContactSyncIsolate: Error during sync - $e");
      log(stack.toString());
    }

    // Isolate will exit after this function completes.
  }
}
