import 'package:digital_b_card_demo/utils/app_constant.dart';
import 'package:digital_b_card_demo/widgets/upgrade_dialogue.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../../../dashboard/controllers/dashboard_controller.dart';
import '../../../utils/app_textstyles.dart';
import '../../../widgets/global_bg.dart';
import '../../controllers/profile_setup_controller.dart';
import '../../widgets/preview.dart';
import 'section/display.dart';
import 'section/information.dart';
import 'section/social.dart';

class AddEditProfileScreen extends GetWidget<ProfileSetupController> {
  AddEditProfileScreen({super.key, required this.id, this.isDuplicate = false});
  final String id;
  bool isDuplicate;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.isImagePicked.value = false;
          return;
        }
      },
      child: Stack(
        children: [
          GlobalBg(),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(id.isEmpty ? NEW_PROFILE.tr : EDIT_PROFILE.tr),
              actionsPadding: EdgeInsets.symmetric(horizontal: 16.0),
              actions: [
                GestureDetector(
                  onTap: () {
                    controller.togglePreview();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(color: Colors.lightGreen, width: 1.5),
                    ),
                    child: Text(
                      PREVIEW.tr,
                      style: AppTextStyle.mediumTextstyle.copyWith(
                        fontSize: 14.0,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.0),
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: GestureDetector(
                    onTap: () async {
                      final result = controller.checkCardLimitBeforeCreate();

                      if (result) {
                        if (controller.formKey.currentState!.validate()) {
                          if (controller.isEditing.value &&
                              isDuplicate == false) {
                            await controller.updateProfile().then((value) {});
                          } else if (isDuplicate) {
                            await controller
                                .addProfile(isDuplicate: true)
                                .then((value) {});
                          } else {
                            await controller.addProfile().then((value) {
                              Get.find<DashboardController>().fetchProfiles();
                            });
                          }
                        } else {
                          Get.snackbar(
                            'Oops!',
                            'Please fill all required fields',
                          );
                        }
                      } else {
                        showUpgradeDialog();
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4.0,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: Colors.black, width: 1.5),
                        color: Colors.black,
                      ),
                      child: Text(
                        SAVE.tr,
                        style: AppTextStyle.mediumTextstyle.copyWith(
                          fontSize: 14.0,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                Container(
                  height: 50,

                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        spreadRadius: 1,
                        blurRadius: 1,
                      ),
                    ],
                  ),
                  child: Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => controller.scrollToSection(0),
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: controller.activeSectionIndex.value == 0
                                    ? Colors.lightGreen
                                    : Colors.transparent,
                              ),
                              child: Center(
                                child: Text(
                                  DISPLAY.tr,
                                  style: TextStyle(
                                    color:
                                        controller.activeSectionIndex.value == 0
                                        ? Colors.black
                                        : Colors.black54,
                                    fontWeight:
                                        controller.activeSectionIndex.value == 0
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => controller.scrollToSection(1),
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: controller.activeSectionIndex.value == 1
                                    ? Colors.lightGreen
                                    : Colors.transparent,
                              ),
                              child: Center(
                                child: Text(
                                  INFORMATION.tr,
                                  style: TextStyle(
                                    color:
                                        controller.activeSectionIndex.value == 1
                                        ? Colors.black
                                        : Colors.black54,
                                    fontWeight:
                                        controller.activeSectionIndex.value == 1
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => controller.scrollToSection(2),
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: controller.activeSectionIndex.value == 2
                                    ? Colors.lightGreen
                                    : Colors.transparent,
                              ),
                              child: Center(
                                child: Text(
                                  SOCIAL.tr,
                                  style: TextStyle(
                                    color:
                                        controller.activeSectionIndex.value == 2
                                        ? Colors.black
                                        : Colors.black54,
                                    fontWeight:
                                        controller.activeSectionIndex.value == 2
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Expanded(
                  child: ScrollablePositionedList.builder(
                    padding: EdgeInsets.all(16.0),
                    itemScrollController: controller.itemScrollCtr,
                    itemPositionsListener: controller.itemPositionsListener,
                    itemCount: 3,

                    itemBuilder: (context, index) {
                      switch (index) {
                        case 0:
                          return display();
                        case 1:
                          return information();
                        case 2:
                          return social();
                        default:
                          return const SizedBox();
                      }
                    },
                  ),
                ),
              ],
            ),
            bottomSheet: Obx(
              () => controller.isPreview.value
                  ? preview(context, controller)
                  : SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}
