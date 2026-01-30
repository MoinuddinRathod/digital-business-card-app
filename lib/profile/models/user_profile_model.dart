import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileModel {
  String? profileId;
  String? specialProfileId;
  String? userId; // Added to track owner for directory membership logic
  String cardName;
  PersonalInfo? personalInfo;
  CompanyInfo? companyInfo;
  List<CompanyLocation>? additionalLocations;
  List<ProductService>? productsServices;
  List<SocialLinkItem>? socialLinks;
  CardCustomization? customization;
  String? themeId;
  bool isPrimary;
  bool isDeleted; // Added for account deletion logic
  DateTime? scheduledDeletionDate; // Added for soft delete grace period
  DateTime? modifiedAt;

  UserProfileModel({
    this.userId,
    this.profileId,
    this.specialProfileId,
    this.personalInfo,
    this.companyInfo,
    this.additionalLocations,
    this.productsServices,
    this.socialLinks,
    this.customization,
    this.themeId,
    this.isPrimary = false,
    this.isDeleted = false,
    this.scheduledDeletionDate,
    this.cardName = "New Card",
    this.keywords = const [],
    this.modifiedAt,
  });

  // Safe Getters for UI Rendering (Instagram-style deletion)
  String get displayName =>
      isDeleted ? "User" : (cardName.isEmpty ? "New Card" : cardName);

  String? get profileImage => isDeleted ? null : personalInfo?.profileImage;

  bool get isProfileAccessible => !isDeleted;

  String? get safeCompanyName => isDeleted ? null : companyInfo?.name;
  String? get safeCompanyAddress => isDeleted ? null : companyInfo?.address;
  String? get safeEmail => isDeleted ? null : companyInfo?.email;

  List<String> keywords;

  Map<String, dynamic> toJson() {
    return {
      'profile_id': profileId,
      'special_profile_id': specialProfileId,
      'card_name': cardName.isEmpty ? 'New Card' : cardName,
      'personalInfo': personalInfo?.toJson(),
      'companyInfo': companyInfo?.toJson(),
      'additionalLocations': additionalLocations
          ?.map((e) => e.toJson())
          .toList(),
      'productsServices': productsServices?.map((e) => e.toJson()).toList(),
      'socialLinks': socialLinks?.map((e) => e.toJson()).toList(),
      'customization': customization?.toJson(),
      'themeId': themeId,
      'isPrimary': isPrimary ? 1 : 0,
      'keywords': keywords,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'profile_id': profileId,
      'card_name': cardName,
      'personalInfo': personalInfo?.toFirestore(),
      'companyInfo': companyInfo?.toFirestore(),
      'additionalLocations': additionalLocations
          ?.map((e) => e.toFirestore())
          .toList(),
      'productsServices': productsServices
          ?.map((e) => e.toFirestore())
          .toList(),
      'socialLinks': socialLinks?.map((e) => e.toFirestore()).toList(),
      'customization': customization?.toFirestore(),
      'themeId': themeId,
      'isPrimary': isPrimary ? 1 : 0,
      'keywords': keywords,
      'modifiedAt': FieldValue.serverTimestamp(),
    };
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    var isPrimary = json['isPrimary'] == 1;
    log(
      " hy bro this is primary or not :::---::: --- > ${isPrimary.toString()}",
    );
    return UserProfileModel(
      profileId: json['profile_id'],
      specialProfileId: json['special_profile_id'],
      cardName: json['card_name'] ?? 'Card',
      personalInfo: json['personalInfo'] != null
          ? PersonalInfo.fromJson(json['personalInfo'])
          : null,
      companyInfo: json['companyInfo'] != null
          ? CompanyInfo.fromJson(json['companyInfo'])
          : null,
      additionalLocations: json['additionalLocations'] != null
          ? (json['additionalLocations'] as List)
                .map((e) => CompanyLocation.fromJson(e))
                .toList()
          : null,
      productsServices: json['productsServices'] != null
          ? (json['productsServices'] as List)
                .map((e) => ProductService.fromJson(e))
                .toList()
          : null,
      socialLinks: json['socialLinks'] != null
          ? (json['socialLinks'] as List)
                .map((e) => SocialLinkItem.fromJson(e))
                .toList()
          : null,
      customization: json['customization'] != null
          ? CardCustomization.fromJson(json['customization'])
          : null,
      themeId: json['themeId'],
      isPrimary: (json['isPrimary'] ?? 0) == 1 ? true : false,
      isDeleted: json['isDeleted'] == 1 ? true : false,
      scheduledDeletionDate: json['scheduledDeletionDate'] != null
          ? DateTime.tryParse(json['scheduledDeletionDate'])
          : null,
      keywords: json['keywords'] != null
          ? List<String>.from(json['keywords'])
          : [],
      modifiedAt: json['modifiedAt'] != null
          ? (json['modifiedAt'] is Timestamp
                ? (json['modifiedAt'] as Timestamp).toDate()
                : DateTime.tryParse(json['modifiedAt'].toString()))
          : null,
    );
  }

  factory UserProfileModel.fromFirestore(Map<String, dynamic> data) {
    return UserProfileModel.fromJson(data);
  }
}

class PersonalInfo {
  String? profileImage;
  String? email;
  String? firstName;
  String? lastName;
  List<String> mobile;
  String? address;
  double? latitude;
  double? longitude;

  PersonalInfo({
    this.profileImage,
    this.email,
    this.firstName,
    this.lastName,
    required this.mobile,
    this.address,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() {
    return {
      'profileImage': profileImage,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'mobile': mobile,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  Map<String, dynamic> toFirestore() => toJson();

  factory PersonalInfo.fromJson(Map<String, dynamic> json) {
    return PersonalInfo(
      profileImage: json['profileImage'],
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      mobile: List<String>.from(json['mobile'] ?? []),
      address: json['address'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }

  factory PersonalInfo.fromFirestore(Map<String, dynamic> data) {
    return PersonalInfo.fromJson(data);
  }
}

class CompanyInfo {
  String? name;
  String? logoPath;
  String? address;
  String? email;
  List<String>? phone;
  double? latitude;
  double? longitude;

  CompanyInfo({
    this.name,
    this.logoPath,
    this.address,
    this.email,
    this.phone,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'logoPath': logoPath,
      'address': address,
      'email': email,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  Map<String, dynamic> toFirestore() => toJson();

  factory CompanyInfo.fromJson(Map<String, dynamic> json) {
    return CompanyInfo(
      name: json['name'],
      logoPath: json['logoPath'],
      address: json['address'],
      email: json['email'],
      phone: List<String>.from(json['phone'] ?? []),
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }

  factory CompanyInfo.fromFirestore(Map<String, dynamic> data) {
    return CompanyInfo.fromJson(data);
  }
}

class CompanyLocation {
  String? address;
  String? email;

  double? latitude;
  double? longitude;

  CompanyLocation({this.address, this.email, this.latitude, this.longitude});

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'email': email,

      'latitude': latitude,
      'longitude': longitude,
    };
  }

  Map<String, dynamic> toFirestore() => toJson();

  factory CompanyLocation.fromJson(Map<String, dynamic> json) {
    return CompanyLocation(
      address: json['address'],
      email: json['email'],

      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }

  factory CompanyLocation.fromFirestore(Map<String, dynamic> data) {
    return CompanyLocation.fromJson(data);
  }
}

class ProductService {
  String? name;
  String? keywords;
  String? description;
  List<String>? images;
  List<String>? links;
  List<String>? videos;

  ProductService({
    this.name,
    this.keywords,
    this.description,
    this.images,
    this.links,
    this.videos,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'keywords': keywords,
      'description': description,
      'images': images,
      'links': links,
      'videos': videos,
    };
  }

  Map<String, dynamic> toFirestore() => toJson();

  factory ProductService.fromJson(Map<String, dynamic> json) {
    return ProductService(
      name: json['name'],
      keywords: json['keywords'],
      description: json['description'],
      images: json['images']?.cast<String>(),
      links: json['links']?.cast<String>(),
      videos: json['videos']?.cast<String>(),
    );
  }

  factory ProductService.fromFirestore(Map<String, dynamic> data) {
    return ProductService.fromJson(data);
  }
}

class SocialLinkItem {
  String? platform;
  String? url;

  SocialLinkItem({this.platform, this.url});

  Map<String, dynamic> toJson() {
    return {'platform': platform, 'url': url};
  }

  Map<String, dynamic> toFirestore() => toJson();

  factory SocialLinkItem.fromJson(Map<String, dynamic> json) {
    return SocialLinkItem(platform: json['platform'], url: json['url']);
  }

  factory SocialLinkItem.fromFirestore(Map<String, dynamic> data) {
    return SocialLinkItem.fromJson(data);
  }
}

class CardCustomization {
  String? fontFamily;
  String? fontColor;
  String? primaryColor;
  String? accentColor;
  String? templateId;

  CardCustomization({
    this.fontFamily,
    this.fontColor,
    this.primaryColor,
    this.accentColor,
    this.templateId,
  });

  Map<String, dynamic> toJson() {
    return {
      'fontFamily': fontFamily,
      'fontColor': fontColor,
      'primaryColor': primaryColor,
      'accentColor': accentColor,
      'templateId': templateId,
    };
  }

  Map<String, dynamic> toFirestore() => toJson();

  factory CardCustomization.fromJson(Map<String, dynamic> json) {
    return CardCustomization(
      fontFamily: json['fontFamily'],
      fontColor: json['fontColor'],
      primaryColor: json['primaryColor'],
      accentColor: json['accentColor'],
      templateId: json['templateId'],
    );
  }

  factory CardCustomization.fromFirestore(Map<String, dynamic> data) {
    return CardCustomization.fromJson(data);
  }
}
