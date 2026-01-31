import 'package:digital_b_card_demo/dashboard/views/qr_share_screen.dart';
import 'package:digital_b_card_demo/widgets/business_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/local_storage_service.dart';
import '../../profile/controllers/profile_setup_controller.dart';
import '../../profile/views/add_edit_profile/add_edit_profile_screen.dart';
import '../../settings/controllers/manage_visibility_controller.dart';
import '../../settings/views/manage_visibility/manage_visibility_screen.dart';
import '../../utils/app_textstyles.dart';
import '../../widgets/confirm_dialogue.dart';
import '../../widgets/global_bg.dart';
import '../../widgets/warning_dialogue.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/custom_button.dart';

class CardView extends GetWidget<DashboardController> {
  CardView({super.key});
  final mvCtr = Get.put(ManageVisibilityController());

  @override
  Widget build(BuildContext context) {
    controller.isCurrentSetAsDefault.value = controller.profile.value.isPrimary;
    return PopScope(
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          if (controller.canFetchProfiles.value) {
            controller.isCurrentSetAsDefault.value = false;
            await controller.fetchProfiles();
            controller.canFetchProfiles.value = false;
          }
        }
      },
      child: Stack(
        children: [
          GlobalBg(),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              centerTitle: true,
              title: Obx(
                () => Text(
                  controller.isDefault[controller.profile.value.profileId] ==
                          true
                      ? "${controller.profile.value.cardName} (Default)"
                      : controller.profile.value.cardName,
                ),
              ),
              actions: [
                PopupMenuButton(
                  icon: Icon(Icons.more_horiz),
                  itemBuilder: (context) {
                    return [
                      if (!(controller.isCurrentSetAsDefault.value))
                        PopupMenuItem(
                          value: 'set_as_default',
                          child: Text(
                            'Set as default',
                            style: AppTextStyle.mediumTextstyle.copyWith(
                              color: Colors.green,
                            ),
                          ),
                        ),
                      if (!(controller.isCurrentSetAsDefault.value))
                        PopupMenuItem(
                          value: 'manage_visibility',
                          child: Text(
                            'Manage Visibility',
                            style: AppTextStyle.mediumTextstyle.copyWith(
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      if (!(controller.isCurrentSetAsDefault.value))
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'delete',
                            style: AppTextStyle.mediumTextstyle.copyWith(
                              color: Colors.red,
                            ),
                          ),
                        ),

                      PopupMenuItem(
                        value: 'duplicate',
                        child: Text(
                          'duplicate',
                          style: AppTextStyle.mediumTextstyle.copyWith(
                            color: const Color.fromARGB(255, 21, 16, 16),
                          ),
                        ),
                      ),
                    ];
                  },
                  onSelected: (value) async {
                    if (value == 'set_as_default') {
                      if (!(controller.isCurrentSetAsDefault.value)) {
                        controller.setDefaultProfile(
                          controller.profile.value.profileId!,
                        );
                      } else {
                        Get.snackbar(
                          'Oops!',
                          'This profile is already set as default',
                        );
                      }
                    }
                    if (value == 'manage_visibility') {
                      Get.to(
                        () => ManageVisibilityScreen(
                          name: controller.profile.value.cardName,
                          profileId: controller.profile.value.profileId!,
                        ),
                      );
                    }
                    if (value == 'delete') {
                      controller.isCurrentSetAsDefault.value
                          ? showIconWarningDialog(
                              title: 'Oops!',
                              message:
                                  'You cannot delete the default controller.profile, set another controller.profile as default first',
                            )
                          : showConfirmDialog(
                              title: 'Delete controller.profile',
                              content:
                                  'Are you sure you want to delete this controller.profile?',
                              onConfirm: () {
                                Get.back();
                                controller.deleteProfile(
                                  controller.profile.value.profileId!,
                                );
                              },
                            );
                    }

                    if (value == 'duplicate') {
                      final profileController =
                          Get.find<ProfileSetupController>();
                      profileController.populateControllers(
                        controller.profile.value,
                      );
                      await Get.to(
                        () => AddEditProfileScreen(
                          id: controller.profile.value.profileId ?? '',
                          isDuplicate: true,
                        ),
                      );
                      controller.fetchProfiles();
                    }
                  },
                ),
              ],
            ),
            body: Obx(
              () => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Expanded(
                        child: businessCardWidget(
                          context,
                          profile: controller.profile.value,
                          isCardView: true,
                        ),
                      ),
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),

            bottomSheet: Container(
              color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: customButton(
                        text: 'Edit',
                        isEdit: true,
                        onTap: () async {
                          final profileController =
                              Get.find<ProfileSetupController>();
                          profileController.populateControllers(
                            controller.profile.value,
                          );
                          await Get.to(
                            () => AddEditProfileScreen(
                              id: controller.profile.value.profileId ?? '',
                            ),
                          );
                          controller.fetchProfiles();
                        },
                      ),
                    ),
                    Expanded(
                      child: customButton(
                        text: 'Share',
                        onTap: () {
                          // Show directory selection dialog
                          final profile = controller.profile.value;
                          final userId =
                              LocalStorageService().getUserID() ?? '';
                          final cardName = profile.cardName;

                          if (userId.isEmpty) {
                            Get.snackbar('Error', 'User ID not found');
                            return;
                          }

                          _showQRShareScreen(context);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Show QR Code Share Screen (HiHello Style)
  void _showQRShareScreen(BuildContext context) {
    Get.to(
      () => QRShareScreen(profile: controller.profile.value),
      transition: Transition.downToUp,
      duration: Duration(milliseconds: 300),
    );
  }
}
