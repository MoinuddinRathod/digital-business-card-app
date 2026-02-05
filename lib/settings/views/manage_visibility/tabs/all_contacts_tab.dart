import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../dashboard/controllers/dashboard_controller.dart';
import '../../../controllers/manage_visibility_controller.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_textstyles.dart';

class AllContactsTab extends GetWidget<ManageVisibilityController> {
  const AllContactsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.connections.isEmpty) {
          return const Center(child: Text("No connections found"));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.connections.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final connection = controller.connections[index];
            final assignedProfileName = controller.getProfileName(
              connection.specialProfileId,
            );

            return Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: greyColor.withValues(alpha: 0.2)),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.lightGreen.withValues(alpha: 0.2),
                  child: Text(
                    connection.personalInfo?.firstName?.substring(0, 1) ?? "U",
                    style: const TextStyle(color: Colors.lightGreen),
                  ),
                ),
                title: Text(
                  "${connection.personalInfo?.firstName ?? ""} ${connection.personalInfo?.lastName ?? ""}",
                  style: AppTextStyle.boldTextStyle.copyWith(fontSize: 16),
                ),
                subtitle: Text(
                  "Seen Profile: $assignedProfileName",
                  style: AppTextStyle.regularStyle.copyWith(
                    fontSize: 13,
                    color: Colors.blueGrey,
                  ),
                ),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: () => _showProfilePicker(context, connection.userId!),
              ),
            );
          },
        );
      }),
    );
  }

  void _showProfilePicker(BuildContext context, String targetUid) {
    final dashController = Get.find<DashboardController>();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select Visible Profile",
              style: AppTextStyle.boldTextStyle.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 16),
            const Text(
              "Choose which profile this connection will see when they visit your link or view your card.",
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ...dashController.profiles.map((profile) {
              return ListTile(
                title: Text(profile.cardName),
                trailing: profile.isPrimary
                    ? const Text(
                        "Default",
                        style: TextStyle(
                          color: Colors.lightGreen,
                          fontSize: 12,
                        ),
                      )
                    : null,
                onTap: () {
                  controller.updateConnectionProfile(
                    targetUid,
                    profile.profileId!,
                  );
                  Get.back();
                },
              );
            }).toList(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
