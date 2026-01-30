import 'dart:developer';
import 'dart:io';

import 'package:image_picker/image_picker.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_routes.dart';
import '../../core/services/local_storage_service.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../network/services/local_db_service.dart';
import '../../utils/app_constant.dart';
import '../../widgets/loading_dialogue.dart';
import '../../widgets/upgrade_dialogue.dart';
import '../models/user_profile_model.dart';
import '../views/step_preview.dart';

class ProfileSetupController extends GetxController
    with GetSingleTickerProviderStateMixin {
  // Navigation
  var currentStep = 0.obs;
  late PageController pageController;

  // form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Card
  final TextEditingController cardNameController = TextEditingController();

  // Step 1: Personal Info
  RxString profileImagePath = ''.obs;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  // Keywords
  var keywords = <String>[].obs;
  final TextEditingController keywordController = TextEditingController();

  // Step 2: Company Info
  final TextEditingController companyNameController = TextEditingController();
  final TextEditingController companyAddressController =
      TextEditingController();
  final TextEditingController companyEmailController = TextEditingController();
  final TextEditingController companyPhoneController = TextEditingController();

  // Additional Locations
  var companyLocations = <CompanyLocation>[].obs;

  // Products/Services
  var productsServices = <ProductService>[].obs;

  // Social Links
  var socialItems = <SocialLinkItem>[].obs;

  // Customization Options
  var selectedTemplateId = 'template_1'.obs;
  var selectedFontFamily = 'Inter_18pt-Regular'.obs;
  var selectedFontStyle = 'Regular'.obs;
  var selectedFontColor = '0xFFFFFFFF'.obs; // White
  var selectedPrimaryColor = '0xFF8BC34A'.obs; // Light Green
  var selectedAccentColor = '0xFFFF9800'.obs; // Orange

  RxBool isFirstNameEmpty = true.obs;

  // Step 4: Theme
  var selectedThemeId = 'template_1'.obs;

  // Edit Mode

  // Edit Mode
  var isEditing = false.obs;
  String? currentProfileId;

  // Font options
  final fontFamilies = [
    'Inter_18pt-Regular',
    'Inter_18pt-Medium',
    'Inter_18pt-SemiBold',
    'Inter_18pt-Bold',
  ];

  // Scroll Controller
  final ItemScrollController itemScrollCtr = ItemScrollController();
  final ItemPositionsListener itemPositionsListener =
      ItemPositionsListener.create();
  var activeSectionIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    clearControllers();
    tabController = TabController(length: 3, vsync: this);
    pageController = PageController();

    // Listen to scroll positions to update active tab
    itemPositionsListener.itemPositions.addListener(() {
      // Skip updates during programmatic scrolling to prevent jumping
      if (_isScrollingProgrammatically) return;

      final positions = itemPositionsListener.itemPositions.value;
      if (positions.isNotEmpty) {
        // Find the item that is MOST visible (has the largest visible portion)
        // This prevents jumping when transitioning between sections

        ItemPosition? mostVisibleItem;
        double maxVisibility = 0.0;

        for (var position in positions) {
          // Calculate how much of this item is visible (0.0 to 1.0)
          final itemLeadingEdge = position.itemLeadingEdge;
          final itemTrailingEdge = position.itemTrailingEdge;

          // Visibility is the portion of the item that's on screen
          // If leading edge is negative, item starts above viewport
          // If trailing edge > 1, item extends below viewport
          final visibleStart = itemLeadingEdge < 0 ? 0.0 : itemLeadingEdge;
          final visibleEnd = itemTrailingEdge > 1 ? 1.0 : itemTrailingEdge;
          final visibility = visibleEnd - visibleStart;

          if (visibility > maxVisibility) {
            maxVisibility = visibility;
            mostVisibleItem = position;
          }
        }

        if (mostVisibleItem != null &&
            activeSectionIndex.value != mostVisibleItem.index) {
          activeSectionIndex.value = mostVisibleItem.index;
        }
      }
    });
  }

  // Flag to prevent listener interference during programmatic scroll
  bool _isScrollingProgrammatically = false;

  void scrollToSection(int index) async {
    _isScrollingProgrammatically = true;
    activeSectionIndex.value = index;

    await itemScrollCtr.scrollTo(
      index: index,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );

    // Re-enable listener after scroll animation completes
    await Future.delayed(const Duration(milliseconds: 600));
    _isScrollingProgrammatically = false;
  }

  Future<void> nextStep() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (currentStep.value < 1) {
      currentStep.value++;
      pageController.animateToPage(
        currentStep.value,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Get.to(() => FirstTimeCardPreview());
    }
  }

  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
      pageController.animateToPage(
        currentStep.value,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // Add new location
  void addLocation() {
    companyLocations.add(CompanyLocation());
  }

  // Template Selection Logic
  void selectTemplate(String templateId) {
    if (selectedTemplateId.value == templateId) {
      // User selected existing template - do NOT reset styles
      return;
    }

    // User selected new template
    selectedTemplateId.value = templateId;
    isTemplateChanged.value = true;

    // Reset styles to default for the new template
    final templateInfo = _getTemplateDefaultInfo(templateId);
    if (templateInfo != null) {
      if (templateInfo['primaryColor'] != null)
        selectedPrimaryColor.value = templateInfo['primaryColor']!;
      if (templateInfo['fontColor'] != null)
        selectedFontColor.value = templateInfo['fontColor']!;
      if (templateInfo['accentColor'] != null)
        selectedAccentColor.value = templateInfo['accentColor']!;
      if (templateInfo['fontFamily'] != null)
        selectedFontFamily.value = templateInfo['fontFamily']!;
    }
  }

  Map<String, String>? _getTemplateDefaultInfo(String id) {
    // Define defaults matching Template classes
    final templates = [
      {
        'id': 'template_1',
        'primaryColor': '0xFF8BC34A', // Green
        'fontColor': '0xFFFFFFFF', // White
        'accentColor': '0xFFFF9800', // Orange
        'fontFamily': 'Inter_18pt-Regular',
      },
      {
        'id': 'template_2',
        'primaryColor': '0xFF2196F3', // Blue
        'fontColor': '0xFF212121', // Dark
        'accentColor': '0xFFFF9800', // Default fallback
        'fontFamily': 'Inter_18pt-Regular',
      },
      {
        'id': 'template_3',
        'primaryColor': '0xFF9C27B0', // Purple
        'fontColor': '0xFFFFFFFF', // White
        'accentColor': '0xFFFF9800', // Orange
        'fontFamily': 'Inter_18pt-Regular',
      },
      {
        'id': 'template_4',
        'primaryColor': '0xFF97F805', // Lime Green (from Template4 file)
        'fontColor': '0xFF212121', // Dark
        'accentColor': '0xFFFFF700', // Yellow/Gold
        'fontFamily': 'Inter_18pt-Regular',
      },
    ];
    return templates.firstWhereOrNull((t) => t['id'] == id);
  }

  // Remove location
  void removeLocation(int index) {
    if (index < companyLocations.length) {
      companyLocations.removeAt(index);
    }
  }

  // Add new product/service
  void addProductService() {
    productsServices.add(ProductService());
  }

  // Remove product/service
  void removeProductService(int index) {
    if (index < productsServices.length) {
      productsServices.removeAt(index);
    }
  }

  void addSocialLink(String platform) {
    socialItems.add(SocialLinkItem(platform: platform, url: ''));
    // Auto-scroll to social section (index 2) when adding a link
    scrollToSection(2);
  }

  void removeSocialLink(int index) {
    if (index < socialItems.length) {
      socialItems.removeAt(index);
    }
  }

  void updateSocialLink(int index, String url) {
    if (index < socialItems.length) {
      socialItems[index].url = url;
      socialItems.refresh();
    }
  }

  // tab controller
  late TabController tabController;

  // isPreview
  RxBool isPreview = false.obs;

  // toggle preview
  void togglePreview() {
    prepareProfileForReview();
    isPreview.value = !isPreview.value;
    if (!isPreview.value) {
      isTemplateChanged.value = false;
    }
  }

  RxBool isTemplateChanged = false.obs;

  @override
  void onClose() {
    pageController.dispose();
    tabController.dispose();
    emailController.dispose();
    cardNameController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    mobileController.dispose();
    addressController.dispose();
    companyNameController.dispose();
    companyAddressController.dispose();
    companyEmailController.dispose();
    companyPhoneController.dispose();
    keywordController.dispose();
    super.onClose();
  }

  // Keywords logic
  void addKeyword() {
    final text = keywordController.text.trim();
    if (text.isNotEmpty) {
      if (keywords.length >= 2) {
        Get.snackbar("Limit Reached", "You can only add up to 2 keywords.");
        return;
      }
      if (text.length > 20) {
        Get.snackbar("Too Long", "Keyword must be 20 characters or less.");
        return;
      }
      if (!keywords.contains(text)) {
        keywords.add(text);
        keywordController.clear();
      } else {
        Get.snackbar("Duplicate", "Keyword already exists.");
      }
    }
  }

  void removeKeyword(String keyword) {
    keywords.remove(keyword);
  }

  // pick image
  Future<void> pickImage() async {
    isImagePicked.value = true;
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      profileImagePath.value = image.path;
    }
  }

  /// firebase methods
  /// firebase firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  RxBool isLoading = false.obs;

  /// setup first profile
  Future<void> setupFirstProfile({required String userId}) async {
    try {
      isLoading.value = true;
      String phone = LocalStorageService().getUserName() ?? '';
      String? path;
      if (profileImagePath.value.isNotEmpty) {
        path = await uploadImage(profileImagePath.value);
      }
      final profile = UserProfileModel(
        cardName: 'Primary',
        personalInfo: PersonalInfo(
          profileImage: path,
          email: emailController.text,
          firstName: firstNameController.text,
          lastName: lastNameController.text,
          mobile: [phone],
        ),
        customization: CardCustomization(
          templateId: selectedTemplateId.value,
          fontFamily: selectedFontFamily.value,
          fontColor: selectedFontColor.value,
          primaryColor: selectedPrimaryColor.value,
          accentColor: selectedAccentColor.value,
        ),
        themeId: 'template_1',
        isPrimary: true, // First time setup
      );

      await _firestore
          .collection(USERS)
          .doc(userId)
          .collection(PROFILES)
          .add(profile.toFirestore())
          .then((value) async {
            print(value.id);
            LocalStorageService().storeDefaultProfileId(profileId: value.id);
            await _firestore
                .collection(USERS)
                .doc(userId)
                .collection(PROFILES)
                .doc(value.id)
                .update({'profile_id': value.id});
            profile.profileId = value.id;
            profile.isPrimary = true;
            await DatabaseHelper.instance.saveProfiles([profile]);
          });

      // Navigate to Dashboard with the created profile
      Get.offAllNamed(AppRoutes.dashboardScreen);
    } catch (e) {
      log('Error setting up first profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /////////////////// Add or Edit Profile ///////////////////
  // Prepare profile model for review
  UserProfileModel? userProfile;
  void prepareProfileForReview() {
    userProfile = UserProfileModel(
      profileId: currentProfileId,
      isPrimary: isPrimaryProfile,
      cardName: cardNameController.text,
      personalInfo: PersonalInfo(
        profileImage: profileImagePath.value,
        email: emailController.text,
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        address: addressController.text,
        mobile: [if (mobileController.text.isNotEmpty) mobileController.text],
      ),
      keywords: keywords,
      companyInfo: CompanyInfo(
        name: companyNameController.text,
        address: companyAddressController.text,
        email: companyEmailController.text,
        phone: [
          if (companyPhoneController.text.isNotEmpty)
            companyPhoneController.text,
        ],
      ),
      socialLinks: socialItems,
      additionalLocations: companyLocations,
      productsServices: productsServices,
      customization: CardCustomization(
        templateId: selectedTemplateId.value,
        fontFamily: selectedFontFamily.value,
        fontColor: selectedFontColor.value,
        primaryColor: selectedPrimaryColor.value,
        accentColor: selectedAccentColor.value,
      ),
      themeId: selectedTemplateId.value,
    );
  }

  clearControllers() {
    isEditing.value = false;
    currentProfileId = null;
    cardNameController.text = 'New Card';
    profileImagePath.value = '';
    emailController.clear();
    firstNameController.clear();
    lastNameController.clear();
    mobileController.clear();
    addressController.clear();
    companyNameController.clear();
    companyAddressController.clear();
    companyEmailController.clear();
    companyPhoneController.clear();
    socialItems.clear();
    companyLocations.clear();
    productsServices.clear();
    keywords.clear();
    keywordController.clear();
    selectedTemplateId.value = 'template_1';
    selectedFontFamily.value = 'Inter_18pt-Regular';
    selectedFontStyle.value = 'Regular';
    selectedFontColor.value = '0xFFFFFFFF';
    selectedPrimaryColor.value = '0xFF8BC34A';
    selectedAccentColor.value = '0xFFFF9800';
  }

  // is primary profile edited
  bool isPrimaryProfile = false;

  void populateControllers(UserProfileModel profile) {
    isEditing.value = true;
    isPrimaryProfile = profile.isPrimary;
    currentProfileId = profile.profileId;

    cardNameController.text = profile.cardName;

    // Personal Info
    if (profile.personalInfo != null) {
      profileImagePath.value = profile.personalInfo!.profileImage ?? '';
      emailController.text = profile.personalInfo!.email ?? '';
      firstNameController.text = profile.personalInfo!.firstName ?? '';
      lastNameController.text = profile.personalInfo!.lastName ?? '';
      mobileController.text = (profile.personalInfo!.mobile.isNotEmpty)
          ? profile.personalInfo!.mobile.first
          : '';
      addressController.text = profile.personalInfo!.address ?? '';
    }

    if (profile.keywords.isNotEmpty) {
      keywords.assignAll(profile.keywords);
    } else {
      keywords.clear();
    }

    // Company Info
    if (profile.companyInfo != null) {
      companyNameController.text = profile.companyInfo!.name ?? '';
      companyAddressController.text = profile.companyInfo!.address ?? '';
      companyEmailController.text = profile.companyInfo!.email ?? '';
      companyPhoneController.text =
          (profile.companyInfo!.phone != null &&
              profile.companyInfo!.phone!.isNotEmpty)
          ? profile.companyInfo!.phone!.first
          : '';
    }

    // Arrays
    if (profile.socialLinks != null) {
      socialItems.assignAll(profile.socialLinks!);
    } else {
      socialItems.clear();
    }

    if (profile.additionalLocations != null) {
      companyLocations.assignAll(profile.additionalLocations!);
    } else {
      companyLocations.clear();
    }

    if (profile.productsServices != null) {
      productsServices.assignAll(profile.productsServices!);
    } else {
      productsServices.clear();
    }

    // Customization
    if (profile.customization != null) {
      selectedTemplateId.value =
          profile.customization!.templateId ?? 'template_1';

      selectedFontFamily.value =
          profile.customization!.fontFamily ?? 'Inter_18pt-Regular';
      selectedFontColor.value =
          profile.customization!.fontColor ?? '0xFFFFFFFF';
      selectedPrimaryColor.value =
          profile.customization!.primaryColor ?? '0xFF8BC34A';
      selectedAccentColor.value =
          profile.customization!.accentColor ?? '0xFFFF9800';
    }
  }

  // add profile
  Future<void> addProfile({bool isDuplicate = false}) async {
    try {
      String userID = LocalStorageService().getUserID() ?? '';

      if (userID.isEmpty) {
        return;
      }

      // Check card limit FIRST before showing loading dialog
      await fetchUserCardCount();
      if (!checkCardLimitBeforeCreate()) {
        return; // Limit reached, dialog shown
      }

      showLoadingDialogue();
      prepareProfileForReview();
      String? path;
      if (isImagePicked.value) {
        if (profileImagePath.value.isNotEmpty) {
          path = await uploadImage(profileImagePath.value);
        }
        userProfile!.personalInfo!.profileImage = path;
      }

      if (isDuplicate) {
        userProfile!.isPrimary = false;
        print(
          "isDuplicate profile set to false : : : : : :: : : :  : : : :: : : : - ${userProfile!.isPrimary}",
        );
      }

      await _firestore
          .collection(USERS)
          .doc(userID)
          .collection(PROFILES)
          .add(userProfile!.toFirestore())
          .then((value) async {
            await _firestore
                .collection(USERS)
                .doc(userID)
                .collection(PROFILES)
                .doc(value.id)
                .update({'profile_id': value.id});
          });

      // Increment card count after successful creation
      await incrementCardCount();

      // Navigate to Dashboard with the created profile
      Get.back();
      Get.back();
      Get.snackbar('success', 'Profile added successfully');
    } catch (e) {
      log('error (addProfile) : : : :  : :  : $e');
      Get.back();
      Get.snackbar('error', 'Failed to add profile');
    }
  }

  // Update Profile
  Future<void> updateProfile() async {
    try {
      String userID = LocalStorageService().getUserID() ?? '';
      if (userID.isEmpty || currentProfileId == null) {
        return;
      }
      showLoadingDialogue();
      prepareProfileForReview();
      if (isImagePicked.value) {
        String? path;
        if (profileImagePath.value.isNotEmpty) {
          path = await uploadImage(profileImagePath.value);
        }
        userProfile!.personalInfo!.profileImage = path;
      }

      // Update in Firestore
      await _firestore
          .collection(USERS)
          .doc(userID)
          .collection(PROFILES)
          .doc(currentProfileId)
          .update(userProfile!.toFirestore());

      // Check if this is the default profile/primary
      // If needed, check logic here. For now assume just updating content.
      if (userProfile != null) {
        Get.find<DashboardController>().setProfile(userProfile!);
      }

      Get.back(); // Hide loading
      Get.back(); // Back to previous screen (Dashboard?)
      Get.snackbar(
        'Success',
        'Profile updated successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.back(); // Hide loading
      log('Error updating profile: $e');
      Get.snackbar(
        'Error',
        'Failed to update profile',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // image upload
  Future<String> uploadImage(String imagePath) async {
    final fileName = DateTime.now().millisecondsSinceEpoch.toString();
    final path = 'uploads/$fileName';
    await Supabase.instance.client.storage
        .from('images')
        .upload(path, File(imagePath))
        .then((value) {
          print("image uploaded successfully! $value");
        });
    return path;
  }

  RxBool canFetchProfiles = false.obs;

  // Card creation limit (max 3 per user)
  static const int MAX_CARDS_PER_USER = 3;
  RxInt userCardCount = 0.obs;

  // Fetch user card count from Firestore
  Future<void> fetchUserCardCount() async {
    try {
      final userId = LocalStorageService().getUserID();
      if (userId == null) return;

      final userDoc = await _firestore.collection(USERS).doc(userId).get();
      if (userDoc.exists) {
        userCardCount.value = userDoc.data()?['createdCardCount'] ?? 0;
      }
    } catch (e) {
      log("error (fetchUserCardCount) : : :  -- > ${e.toString()}");
    }
  }

  // Check if user can create more cards
  bool get canCreateCard => userCardCount.value < MAX_CARDS_PER_USER;

  // Check card limit before allowing creation
  bool checkCardLimitBeforeCreate() {
    if (!canCreateCard) {
      showUpgradeDialog();
      return false;
    }
    return true;
  }

  // Increment card count in Firestore (called after successful profile creation)
  Future<void> incrementCardCount() async {
    try {
      final userId = LocalStorageService().getUserID();
      if (userId == null) return;

      await _firestore.collection(USERS).doc(userId).update({
        'createdCardCount': FieldValue.increment(1),
      });

      userCardCount.value++;
    } catch (e) {
      log("error (incrementCardCount) : : :  -- > ${e.toString()}");
    }
  }

  // Decrement card count when profile is deleted
  Future<void> decrementCardCount() async {
    try {
      final userId = LocalStorageService().getUserID();
      if (userId == null) return;

      await _firestore.collection(USERS).doc(userId).update({
        'createdCardCount': FieldValue.increment(-1),
      });

      if (userCardCount.value > 0) {
        userCardCount.value--;
      }
    } catch (e) {
      log("error (decrementCardCount) : : :  -- > ${e.toString()}");
    }
  }

  // is image picked from phone
  RxBool isImagePicked = false.obs;
}
