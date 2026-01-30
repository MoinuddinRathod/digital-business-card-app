import '../entities/contact_entity.dart';

abstract class ContactRepository {
  Future<void> syncContacts(
    List<ContactEntity> deviceContacts,
    String currentUserId,
  );
}
