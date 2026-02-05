import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../dashboard/controllers/dashboard_controller.dart';
import '../../../controllers/manage_visibility_controller.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_textstyles.dart';

class AllDirectoriesTab extends GetWidget<ManageVisibilityController> {
  const AllDirectoriesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.directories.isEmpty) {
          return const Center(
            child: Text("You are not a member of any directory"),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.directories.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final directory = controller.directories[index];
            final profileId = controller.directoryProfileIds[directory.id];
            final assignedProfileName = controller.getProfileName(profileId);

            return Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: greyColor.withValues(alpha: 0.2)),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.orange.withValues(alpha: 0.2),
                  child: const Icon(
                    Icons.folder_shared_outlined,
                    color: Colors.orange,
                  ),
                ),
                title: Text(
                  directory.name,
                  style: AppTextStyle.boldTextStyle.copyWith(fontSize: 16),
                ),
                subtitle: Text(
                  "Shared Profile: $assignedProfileName",
                  style: AppTextStyle.regularStyle.copyWith(
                    fontSize: 13,
                    color: Colors.blueGrey,
                  ),
                ),
                trailing: const Icon(Icons.settings_outlined, size: 20),
                onTap: () => _showProfilePicker(context, directory.id!),
              ),
            );
          },
        );
      }),
    );
  }

  void _showProfilePicker(BuildContext context, String directoryId) {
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
              "Select Shared Profile",
              style: AppTextStyle.boldTextStyle.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 16),
            const Text(
              "This profile will be shown to other members of this directory and anyone who finds you through it.",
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
                  controller.updateDirectoryProfile(
                    directoryId,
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
