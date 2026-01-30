import 'package:digital_b_card_demo/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../dashboard/controllers/dashboard_controller.dart';
import '../../../utils/app_textstyles.dart';
import '../../../widgets/global_bg.dart';
import 'manage_visibility_screen.dart';

class AllCardsScreen extends GetWidget<DashboardController> {
  AllCardsScreen({super.key, this.isFromDefault = false});
  final bool isFromDefault;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          if (controller.canFetchProfiles.value) {
            controller.fetchProfiles();
            controller.canFetchProfiles.value = false;
          }
        }
      },
      child: Stack(
        children: [
          GlobalBg(),
          Scaffold(
            appBar: AppBar(
              title: Text(
                isFromDefault ? 'Set Default Profile' : 'All profiles',
                style: AppTextStyle.boldTextStyle.copyWith(
                  fontSize: 20,
                  height: 2,
                ),
              ),
              centerTitle: true,
            ),
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: SearchBar(
                    constraints: BoxConstraints(maxHeight: 40, minHeight: 40),
                    hintText: 'Search',
                    backgroundColor: WidgetStatePropertyAll(
                      greyColor.withValues(alpha: 0.2),
                    ),
                    elevation: WidgetStatePropertyAll(0),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Obx(
                    () => ListView.builder(
                      itemCount: controller.profiles.length,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8.0,
                      ),
                      itemBuilder: (context, index) {
                        final profile = controller.profiles[index];
                        return GestureDetector(
                          onTap: () {
                            if (!isFromDefault && !profile.isPrimary) {
                              Get.to(
                                () => ManageVisibilityScreen(
                                  name: profile.cardName,
                                  profileId: profile.profileId,
                                ),
                              );
                            }
                          },
                          child: Container(
                            margin: EdgeInsets.symmetric(vertical: 8),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8.0,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                width: 1.2,
                                color: greyColor.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        profile.cardName,
                                        style: AppTextStyle.boldTextStyle
                                            .copyWith(fontSize: 18, height: 2),
                                      ),
                                    ),

                                    // if user navigate for setting up default profile
                                    isFromDefault
                                        ? Obx(
                                            () => Checkbox(
                                              checkColor: Colors.white,
                                              activeColor: Colors.lightGreen,

                                              overlayColor:
                                                  WidgetStatePropertyAll(
                                                    Colors.transparent,
                                                  ),

                                              value:
                                                  controller.isDefault[profile
                                                      .profileId] ??
                                                  profile.isPrimary,
                                              onChanged: (value) {
                                                if (!(controller
                                                        .isDefault[profile
                                                        .profileId] ??
                                                    profile.isPrimary)) {
                                                  controller.setDefaultProfile(
                                                    profile.profileId!,
                                                  );
                                                } else {
                                                  Get.snackbar(
                                                    'Hey!',
                                                    'Profile is already default!',
                                                  );
                                                }
                                              },
                                            ),
                                          )
                                        : profile.isPrimary
                                        ? Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border.all(
                                                width: 1.2,
                                                color: greyColor.withValues(
                                                  alpha: 0.2,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              'Default',
                                              style: AppTextStyle.regularStyle
                                                  .copyWith(
                                                    fontSize: 12,
                                                    height: 2,
                                                    color: Colors.lightGreen,
                                                  ),
                                            ),
                                          )
                                        : const Icon(
                                            Icons.arrow_forward_ios,
                                            size: 16,
                                          ),
                                  ],
                                ),

                                SizedBox(height: 8.0),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
