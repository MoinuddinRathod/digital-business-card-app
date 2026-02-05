import 'package:digital_b_card_demo/widgets/business_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../auth/controllers/auth_controller.dart';
import '../../core/services/local_storage_service.dart';
import '../../utils/app_constant.dart';
import '../../widgets/global_bg.dart';
import '../../widgets/primary_button.dart';
import '../controllers/profile_setup_controller.dart';
import '../models/user_profile_model.dart';

class FirstTimeCardPreview extends GetWidget<ProfileSetupController> {
  FirstTimeCardPreview({super.key});

  @override
  Widget build(BuildContext context) {
    String phone = Get.find<AuthController>().phoneController.text;
    if (phone.isEmpty) {
      phone = LocalStorageService().getUserName() ?? '';
    }

    final profile = UserProfileModel(
      cardName: 'Primary',
      personalInfo: PersonalInfo(
        profileImage: controller.profileImagePath.value,
        email: controller.emailController.text,
        firstName: controller.firstNameController.text,
        lastName: controller.lastNameController.text,
        mobile: phone.isNotEmpty ? [phone] : [],
      ),
      customization: CardCustomization(
        templateId: controller.selectedTemplateId.value,
        fontFamily: controller.selectedFontFamily.value,
        fontColor: controller.selectedFontColor.value,
        primaryColor: controller.selectedPrimaryColor.value,
        accentColor: controller.selectedAccentColor.value,
      ),
      themeId: 'template_1',
      isPrimary: true, // First time setup
    );
    return Stack(
      children: [
        GlobalBg(),
        Scaffold(
          appBar: AppBar(backgroundColor: Colors.transparent),
          backgroundColor: Colors.transparent,
          body: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: Center(
              child: Column(
                children: [
                  Text(
                    'Congratulations! ',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your first card is ready!',
                    style: TextStyle(color: Colors.grey),
                  ),
                  SizedBox(height: 32),
                  Expanded(
                    child: businessCardWidget(
                      context,
                      profile: profile,
                      isCardView: true,
                    ),
                  ),

                  Obx(
                    () => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 16.0,
                      ),
                      child: PrimaryButton(
                        text: FINISH_SETUP.tr,
                        isEnable: controller.isLoading.value == false,
                        isLoading: controller.isLoading.value,
                        onTap: () async {
                          String? userId = LocalStorageService().getUserID();
                          if (userId != null) {
                            await controller.setupFirstProfile(userId: userId);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
