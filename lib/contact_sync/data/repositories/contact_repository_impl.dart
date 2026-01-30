import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:digital_b_card_demo/contact_sync/data/models/contact_model.dart';
import 'package:digital_b_card_demo/contact_sync/domain/entities/contact_entity.dart';
import 'package:digital_b_card_demo/contact_sync/domain/repositories/contact_repository.dart';

import '../../../network/services/local_db_service.dart';

class ContactRepositoryImpl implements ContactRepository {
  final FirebaseFirestore _firestore;

  ContactRepositoryImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> syncContacts(
    List<ContactEntity> deviceContacts,
    String currentUserId,
  ) async {
    final batch = _firestore.batch();
    final userDocRef = _firestore.collection('users').doc(currentUserId);
    final usersCollection = _firestore.collection('users');

    // 1. Normalize all device contacts
    // We map normalized phone -> ContactEntity to easily retrieve later
    Map<String, ContactEntity> normalizedContacts = {};

    for (var contact in deviceContacts) {
      String? normalized = _normalizePhoneNumber(contact.phoneNumber);
      if (normalized != null) {
        normalizedContacts[normalized] = contact;
      }
    }

    if (normalizedContacts.isEmpty) {
      log("No valid contacts to sync.");
      return;
    }

    List<String> allPhoneNumbers = normalizedContacts.keys.toList();

    // 2. Identify Registered Users vs Non-Registered
    // Chunking for Firestore 'whereIn' (max 10)
    Set<String> foundUserPhoneNumbers = {};
    Map<String, String> phoneToUidMap = {};

    int chunkSize = 10;
    for (var i = 0; i < allPhoneNumbers.length; i += chunkSize) {
      List<String> chunk = allPhoneNumbers.sublist(
        i,
        i + chunkSize > allPhoneNumbers.length
            ? allPhoneNumbers.length
            : i + chunkSize,
      );

      try {
        final querySnapshot = await usersCollection
            .where('username', whereIn: chunk)
            .get();

        for (var doc in querySnapshot.docs) {
          Map<String, dynamic> data = doc.data();
          if (data.containsKey('username')) {
            String foundPhone = data['username'];
            foundUserPhoneNumbers.add(foundPhone);
            phoneToUidMap[foundPhone] = doc.id;
          }
        }
      } catch (e) {
        log("Error querying chunk: $e");
      }
    }

    // 3. Prepare Synced Contacts (ALL contacts go here now)
    List<ContactModel> allSyncedContacts = [];

    for (var entry in normalizedContacts.entries) {
      String phone = entry.key;
      ContactEntity entity = entry.value;

      bool isRegistered = foundUserPhoneNumbers.contains(phone);
      String? registeredUid = isRegistered ? phoneToUidMap[phone] : null;

      ContactModel model = ContactModel(
        displayName: entity.displayName,
        phoneNumber: phone, // Store normalized
        isRegistered: isRegistered,
        registeredUid: registeredUid,
      );

      allSyncedContacts.add(model);
    }

    // 4. Batch Writes
    // Write 'synced_contacts'
    for (var contact in allSyncedContacts) {
      // Use Phone Number duplicates
      // in local db
      contact.syncedAt = DateTime.now().toIso8601String();
      await DatabaseHelper.instance.storeContact(contact);
    }

    // 5. Update User Flag
    // Mark sync as done.
    batch.update(userDocRef, {'is_contact_synced': true});

    // Commit batch
    await _safeCommitBatch(batch, allSyncedContacts.length + 1);
  }

  /// Normalizes phone number to E.164 format (+91XXXXXXXXXX)
  String? _normalizePhoneNumber(String raw) {
    // 1. Remove all non-digit characters
    String cleaned = raw.replaceAll(RegExp(r'\D'), '');

    // 2. Check length
    if (cleaned.length == 10) {
      // Assume local number, append +91
      return '+91$cleaned';
    } else if (cleaned.length == 12 && cleaned.startsWith('91')) {
      // Has country code but no plus
      return '+$cleaned';
    } else if (cleaned.length > 10) {
      // Already has country code likely, just ensure + prefix if not present?
      // But we stripped +, so just add it back.
      return '+$cleaned';
    }

    // Invalid length (less than 10), ignore
    return null;
  }

  Future<void> _safeCommitBatch(WriteBatch batch, int totalOps) async {
    // Handling 500 limit is complex with batched writes accumulation.
    // For this robust fix, we will just commit.
    // If ops > 500, in production we'd split.
    try {
      await batch.commit();
    } catch (e) {
      log("Batch commit failed: $e");
    }
  }
}
