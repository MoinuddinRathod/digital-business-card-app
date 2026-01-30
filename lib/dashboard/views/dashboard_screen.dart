import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_routes.dart';
import '../../notifications/views/notifications_screen.dart'
    show NotificationsScreen;
import '../../widgets/business_card_widget.dart';
import '../controllers/dashboard_controller.dart';
import 'card_view.dart';

class DashboardScreen extends GetWidget<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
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
                    onTap: () {
                      Get.to(() => NotificationsScreen());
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

            SizedBox(
              height: MediaQuery.of(context).size.height * 0.7,
              child: Obx(
                () => controller.isLoading.value
                    ? Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        padding: EdgeInsets.only(left: 16.0),
                        shrinkWrap: true,
                        itemCount: controller.profiles.length,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          final profile = controller.profiles[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 16.0),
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
                          );
                        },
                      ),
              ),
            ),

            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                
              ],
            ),
            // SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
