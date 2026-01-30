import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/app_colors.dart';
import '../../widgets/global_bg.dart';
import '../../widgets/primary_button.dart';
import '../../utils/app_constant.dart';
import '../../profile/controllers/profile_setup_controller.dart';
import 'steps/step_email.dart';
import 'steps/step_image.dart';

class SetupProfileFirstTime extends GetWidget<ProfileSetupController> {
  const SetupProfileFirstTime({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GlobalBg(),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                // Header with Progress
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 16.0,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Obx(
                            () => controller.currentStep.value > 0
                                ? IconButton(
                                    icon: Icon(Icons.arrow_back),
                                    onPressed: controller.previousStep,
                                    padding: EdgeInsets.zero,
                                    constraints: BoxConstraints(),
                                  )
                                : SizedBox(width: 24),
                          ),
                          Text(
                            SETUP_PROFILE.tr,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          TextButton(
                            onPressed: () {
                              // skip email
                              switch (controller.currentStep.value) {
                                case 0:
                                  controller.emailController.clear();
                                  break;
                                case 1:
                                  controller.profileImagePath.value = "";
                                  break;
                                default:
                              }
                              controller.nextStep();
                            },
                            child: Text(SKIP.tr),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      // Custom Progress Bar
                      Obx(
                        () => Row(
                          children: List.generate(2, (index) {
                            return Expanded(
                              child: Container(
                                height: 6,
                                margin: EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                  color: index <= controller.currentStep.value
                                      ? primary
                                      : Colors.grey[300],
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content PageView
                Expanded(
                  child: PageView(
                    controller: controller.pageController,
                    physics:
                        NeverScrollableScrollPhysics(), // Only navigate via buttons
                    children: [const StepEmail(), const StepImage()],
                  ),
                ),

                // Bottom Buttons
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Obx(
                    () => PrimaryButton(
                      isLoading: controller.isLoading.value,
                      isEnable: !controller.isLoading.value,
                      text: controller.currentStep.value == 1
                          ? 'Preview'
                          : NEXT.tr,
                      onTap: controller.nextStep,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
