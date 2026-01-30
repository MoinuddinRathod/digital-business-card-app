import 'package:digital_b_card_demo/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:digital_b_card_demo/utils/app_colors.dart';
import 'package:digital_b_card_demo/utils/app_textstyles.dart';
import 'package:digital_b_card_demo/widgets/global_bg.dart';
import '../../core/services/image_service.dart';
import '../../core/services/local_storage_service.dart';
import '../controllers/directory_controller.dart';
import '../controllers/network_controller.dart';
import 'create_directory_screen.dart';

class SelectContactsScreen extends GetView<NetworkController> {
  SelectContactsScreen({
    super.key,
    this.isAddMembers = false,
    this.directoryId,
  });
  final dirCtr = Get.find<DirectoryController>();

  final bool isAddMembers;
  final String? directoryId;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GlobalBg(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(
              isAddMembers ? "Add Members" : "All Contacts",
              style: AppTextStyle.mediumTextstyle.copyWith(fontSize: 22),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Get.back(),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: TextField(
                    onChanged: (val) {
                      controller.searchQuery.value = val;
                    },
                    decoration: InputDecoration(
                      hintText: "Search contacts...",
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ),

                Obx(
                  () => SizedBox(
                    height: dirCtr.selectedProfiles.isNotEmpty ? 100 : 0,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: dirCtr.selectedProfiles.length,
                      itemBuilder: (context, index) {
                        final contact = dirCtr.selectedProfiles[index];
                        String imageUrl =
                            contact.personalInfo?.profileImage != null
                            ? ImageService.getImgUrl(
                                contact.personalInfo!.profileImage!,
                              )
                            : '';

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(100),
                                child: SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        'assets/images/Rectangle.png',
                                        fit: BoxFit.cover,
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    dirCtr.removeProfileId(
                                      contact.profileId!,
                                      contact,
                                    );
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.close,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),

                Obx(() {
                  if (controller.isLoadingSynced.value) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (controller.connectionsList.isEmpty) {
                    return Center(child: Text("No contacts to invite."));
                  }

                  // Use filtered list
                  final contacts = controller.filteredConnections;

                  if (contacts.isEmpty) {
                    return Center(child: Text("No matching contacts found."));
                  }

                  return Expanded(
                    child: ListView.builder(
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        final contact = contacts[index];

                        final name =
                            '${contact.personalInfo?.firstName ?? 'Unknown'} ${contact.personalInfo?.lastName ?? ''}';
                        final phone =
                            contact.personalInfo?.mobile != null &&
                                contact.personalInfo!.mobile.isNotEmpty
                            ? contact.personalInfo!.mobile.first
                            : '';
                        String imageUrl =
                            contact.personalInfo?.profileImage != null
                            ? ImageService.getImgUrl(
                                contact.personalInfo!.profileImage!,
                              )
                            : '';

                        return contact.userId ==
                                LocalStorageService().getUserID()
                            ? SizedBox.shrink()
                            : Container(
                                margin: EdgeInsets.only(bottom: 12),
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: greyColor.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(100),
                                      child: SizedBox(
                                        width: 60,
                                        height: 60,
                                        child: Image.network(
                                          imageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Image.asset(
                                                  'assets/images/Rectangle.png',
                                                  fit: BoxFit.cover,
                                                );
                                              },
                                        ),
                                      ),
                                    ),

                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            style: AppTextStyle.boldTextStyle
                                                .copyWith(fontSize: 16),
                                          ),

                                          Text(
                                            phone,
                                            style: AppTextStyle.regularStyle
                                                .copyWith(color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Obx(
                                      () => Checkbox(
                                        value: dirCtr.selectedProfileIds
                                            .contains(contact.profileId),
                                        onChanged: (value) {
                                          if (contact.profileId != null) {
                                            if (value == true) {
                                              dirCtr.addProfileId(
                                                contact.profileId!,
                                                contact,
                                              );
                                            } else {
                                              dirCtr.removeProfileId(
                                                contact.profileId!,
                                                contact,
                                              );
                                            }
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              );
                      },
                    ),
                  );
                }),

                Obx(
                  () => PrimaryButton(
                    text: isAddMembers ? 'Add Members' : 'Create',
                    isLoading: false,
                    isEnable: dirCtr.selectedProfileIds.isNotEmpty,
                    onTap: () {
                      if (isAddMembers && directoryId != null) {
                        // Always add as regular members, not view-only
                        // View-only members are added via the Send button
                        dirCtr.addMembers(directoryId!, isViewOnly: false);
                      } else {
                        Get.to(() => CreateDirectoryScreen());
                      }
                    },
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
