import 'package:digital_b_card_demo/utils/app_constant.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../core/app_routes.dart';
import '../../../widgets/global_bg.dart';
import '../../../widgets/primary_button.dart';
import '../../../profile/controllers/profile_setup_controller.dart';

class BasicInfoScreen extends GetWidget<ProfileSetupController> {
  const BasicInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GlobalBg(),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/Layer_1.png', width: 250),
                    SizedBox(height: 30),
                    Image.asset('assets/images/onboarding3.png', width: 100),
                    SizedBox(height: 20),
                    Text(
                      LETS_START_WITH_BASIC.tr,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      TELL_US_ABOUT_YOURSELF.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: FIRST_NAME.tr,
                            hint: "John",
                            controller: controller.firstNameController,
                            onChanged: (val) {
                              if (val.isNotEmpty) {
                                controller.isFirstNameEmpty.value = false;
                              } else {
                                controller.isFirstNameEmpty.value = true;
                              }
                            },
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            label: LAST_NAME.tr,
                            hint: "Doe",
                            controller: controller.lastNameController,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 28),
                    // Bottom Buttons
                    Obx(
                      () => PrimaryButton(
                        isLoading: false,
                        text: CONTINUE.tr,
                        isEnable: !controller.isFirstNameEmpty.value,
                        onTap: () {
                          Get.toNamed(AppRoutes.setupProfileFirstTime);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
