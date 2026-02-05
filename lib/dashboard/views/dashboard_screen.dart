import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_routes.dart';
import '../../notifications/controllers/notification_controller.dart';
import '../../notifications/views/notifications_screen.dart'
    show NotificationsScreen;
import '../../profile/controllers/profile_setup_controller.dart';
import '../../profile/models/user_profile_model.dart';
import '../../profile/views/add_edit_profile/add_edit_profile_screen.dart';
import '../../widgets/business_card_widget.dart';
import '../controllers/dashboard_controller.dart';
import 'card_view.dart';
import 'qr_share_screen.dart';

class DashboardScreen extends GetWidget<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PageController pageController = PageController(
      viewportFraction: 0.85,
    );

    // Track the current centered card
    final RxInt currentIndex = 0.obs;

    pageController.addListener(() {
      int next = pageController.page!.round();
      if (currentIndex.value != next) {
        currentIndex.value = next;
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: MediaQuery.of(context).size.height * 0.72 * 0.001,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      Get.find<ProfileSetupController>().clearControllers();
                      Get.toNamed(AppRoutes.addEditProfileScreen);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.lightGreen,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: EdgeInsets.all(4.0),
                      child: Icon(Icons.add),
                    ),
                  ),
                  SizedBox(width: 12.0),
                  GestureDetector(
                    onTap: () async {
                      Get.to(() => NotificationsScreen());
                      await Get.find<NotificationController>()
                          .fetchNotifications();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.lightGreen,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: EdgeInsets.all(4.0),
                      child: Icon(Icons.notifications),
                    ),
                  ),
                ],
              ),
            ),

            // Card List with PageView for better control
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.72,
              child: Obx(
                () => controller.isLoading.value
                    ? Center(child: CircularProgressIndicator())
                    : PageView.builder(
                        controller: pageController,
                        itemCount: controller.profiles.length,
                        onPageChanged: (index) {
                          currentIndex.value = index;
                          controller.setProfile(controller.profiles[index]);
                        },
                        itemBuilder: (context, index) {
                          final profile = controller.profiles[index];
                          return Obx(() {
                            // Scale effect for centered card
                            bool isCentered = currentIndex.value == index;
                            return AnimatedScale(
                              scale: isCentered ? 1.0 : 0.9,
                              duration: Duration(milliseconds: 300),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical:
                                      MediaQuery.of(context).size.height *
                                      0.72 *
                                      0.05,
                                ),
                                child: GestureDetector(
                                  onTap: () {
                                    controller.setProfile(profile);
                                    Get.to(CardView());
                                  },
                                  child: businessCardWidget(
                                    context,
                                    index: index + 1,
                                    profile: profile,
                                  ),
                                ),
                              ),
                            );
                          });
                        },
                      ),
              ),
            ),

            // Edit and Share Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: Obx(() {
                if (controller.isLoading.value || controller.profiles.isEmpty) {
                  return SizedBox.shrink();
                }
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Edit Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final profileCtr = Get.find<ProfileSetupController>();
                          profileCtr.clearControllers();
                          final currentProfile =
                              controller.profiles[currentIndex.value];

                          profileCtr.populateControllers(currentProfile);

                          // Navigate to edit screen with current profile
                          Get.to(
                            () => AddEditProfileScreen(
                              id: currentProfile.profileId ?? '',
                            ),
                          );
                        },
                        icon: Icon(Icons.edit, size: 18),
                        label: Text('Edit'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightGreen,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 12.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                    SizedBox(width: 16.0),
                    // Share Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final currentProfile =
                              controller.profiles[currentIndex.value];
                          _showQRShareScreen(context, currentProfile);
                        },
                        icon: Icon(Icons.share, size: 18),
                        label: Text('Share'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightGreen,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 12.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.72 * 0.01),
          ],
        ),
      ),
    );
  }

  // Show QR Code Share Screen (HiHello Style)
  void _showQRShareScreen(BuildContext context, UserProfileModel profile) {
    Get.to(
      () => QRShareScreen(profile: profile),
      transition: Transition.downToUp,
      duration: Duration(milliseconds: 300),
    );
  }
}
