import 'package:digital_b_card_demo/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/app_textstyles.dart';
import '../../controllers/directory_controller.dart';
import '../../controllers/network_controller.dart';
import '../../widgets/group_info_chip.dart';

import '../../../core/services/local_storage_service.dart';
import '../all_contacts_screen.dart';
import 'directory_screen.dart'; // We might need to replace this later

class DirectoriesTab extends GetView<NetworkController> {
  DirectoriesTab({super.key});

  final directoryController = Get.put(DirectoryController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // 1. New Directory Button
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      directoryController.selectedProfileIds.clear();
                      directoryController.selectedProfiles.clear();
                      Get.to(() => SelectContactsScreen());
                    },
                    icon: Icon(Icons.create_new_folder_outlined, size: 18),
                    label: Text("NEW DIRECTORY"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Directories List
          Expanded(
            child: Obx(() {
              if (directoryController.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              }

              if (directoryController.filteredDirectories.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.folder_off_outlined,
                        size: 48,
                        color: greyColor,
                      ),
                      SizedBox(height: 16),
                      Text(
                        "No directories found",
                        style: AppTextStyle.regularStyle.copyWith(
                          color: greyColor,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8.0),
                itemCount: directoryController.filteredDirectories.length,
                itemBuilder: (context, index) {
                  final directory =
                      directoryController.filteredDirectories[index];

                  return GestureDetector(
                    onTap: () async {
                      // Navigate to Directory Detail
                      Get.to(
                        () => DirectoryScreen(
                          title: directory.name,
                          directoryId: directory.id,
                          admins: directory.admins,
                        ),
                      );
                      if (directory.id != null) {
                        await directoryController.fetchDirectoryMembers(
                          directory.id!,
                        );
                      }
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 8),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12.0,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          width: 1,
                          color: greyColor.withValues(alpha: 0.15),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            minRadius: 35,
                            maxRadius: 35,
                            backgroundImage: AssetImage(
                              'assets/images/Rectangle.png',
                            ),
                          ),
                          SizedBox(width: 10.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        directory.name,
                                        style: AppTextStyle.boldTextStyle
                                            .copyWith(fontSize: 18, height: 2),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  directory.description.isNotEmpty
                                      ? directory.description
                                      : "No description",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyle.regularStyle.copyWith(
                                    fontSize: 12,
                                    color: greyColor,
                                    height: 1.5,
                                  ),
                                ),
                                Row(
                                  children: [
                                    groupInfoChip(
                                      icon: Icons.people_outline_sharp,
                                      label:
                                          '${directory.memberCount} members', // Dynamic count
                                    ),
                                    SizedBox(width: 8),
                                    groupInfoChip(
                                      icon: directory.isPublic
                                          ? Icons.public
                                          : Icons.lock,
                                      label: directory.isPublic
                                          ? 'public'
                                          : 'private',
                                    ),
                                  ],
                                ),

                                SizedBox(height: 8),

                                SizedBox(height: 8),

                                Row(
                                  children: [
                                    // Role Badge
                                    Builder(
                                      builder: (context) {
                                        final myUserId = LocalStorageService()
                                            .getUserID();
                                        final isAdmin = directory.admins
                                            .contains(myUserId);
                                        final isMember = directoryController
                                            .memberIds
                                            .contains(myUserId);
                                        final isPastMember = !isMember;

                                        String roleText;
                                        Color roleColor;
                                        Color backgroundColor;

                                        if (isAdmin) {
                                          roleText = "Admin";
                                          roleColor = Colors.green;
                                          backgroundColor = Colors.green
                                              .withValues(alpha: 0.1);
                                        } else if (isPastMember) {
                                          roleText = "Past Member";
                                          roleColor = Colors.orange;
                                          backgroundColor = Colors.orange
                                              .withValues(alpha: 0.1);
                                        } else {
                                          roleText = "Member";
                                          roleColor = Colors.grey;
                                          backgroundColor = Colors.grey
                                              .withValues(alpha: 0.1);
                                        }

                                        return Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: backgroundColor,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            border: Border.all(
                                              color: roleColor,
                                              width: 0.5,
                                            ),
                                          ),
                                          child: Text(
                                            roleText,
                                            style: AppTextStyle.regularStyle
                                                .copyWith(
                                                  fontSize: 10,
                                                  color: roleColor,
                                                ),
                                          ),
                                        );
                                      },
                                    ),
                                    Spacer(),
                                    Icon(Icons.arrow_forward_ios, size: 12),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
