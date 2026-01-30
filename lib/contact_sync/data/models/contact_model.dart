import '../../domain/entities/contact_entity.dart';

class ContactModel extends ContactEntity {
  int? contactId;
  bool isConnected;
  String? syncedAt;
  bool isRegistered;
  String? registeredUid;
  // Profile information for registered contacts
  String? profileImage;
  String? cardName;
  DateTime? modifiedAt;

  ContactModel({
    this.contactId,
    this.syncedAt,
    required super.displayName,
    required super.phoneNumber,
    this.isConnected = false,
    this.isRegistered = false,
    this.registeredUid,
    this.profileImage,
    this.cardName,
    this.modifiedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'contactId': contactId,
      'syncedAt': syncedAt,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'isConnected': isConnected ? 1 : 0,
      'isRegistered': isRegistered ? 1 : 0,
      'registeredUid': registeredUid,
      'profileImage': profileImage,
      'cardName': cardName,
      'modifiedAt': modifiedAt?.millisecondsSinceEpoch,
    };
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      contactId: json['contactId'],
      syncedAt: json['syncedAt'],
      displayName: json['displayName'],
      phoneNumber: json['phoneNumber'],
      isConnected: json['isConnected'] == 1,
      isRegistered: json['isRegistered'] == 1,
      registeredUid: json['registeredUid'],
      profileImage: json['profileImage'],
      cardName: json['cardName'],
      modifiedAt: json['modifiedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['modifiedAt'])
          : null,
    );
  }

  factory ContactModel.fromEntity(ContactEntity entity) {
    return ContactModel(
      displayName: entity.displayName,
      phoneNumber: entity.phoneNumber,
    );
  }
}
