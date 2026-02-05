import 'package:digital_b_card_demo/widgets/confirm_dialogue.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/services/image_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../notifications/services/notification_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_textstyles.dart';
import '../../controllers/network_controller.dart';
import '../../widgets/suggestions_dialogue.dart';
import '../invite_contacts_screen.dart';
import '../member_profile_view.dart';

class ContactsTab extends GetWidget<NetworkController> {
  const ContactsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top Section: Invite Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await controller.checkContacts(isAuto: false);
                    await controller.fetchSuggestedConnections();
                    await controller.fetchSyncedContacts();

                    Get.to(() => InviteContactsScreen());
                  },
                  icon: Icon(Icons.person_add_alt_1, size: 18),
                  label: Text("INVITE CONTACTS"),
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

        // List Section: Connections
        Expanded(
          child: Obx(() {
            if (controller.isLoadingConnections.value) {
              return ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: 6,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Shimmer.fromColors(
                      baseColor: Colors.grey.withValues(alpha: 0.1),
                      highlightColor: Colors.grey.withValues(alpha: 0.05),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                SizedBox(height: 8),
                                Container(
                                  width: 150,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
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
            }

            if (controller.filteredConnections.isEmpty) {
              if (controller.searchQuery.isNotEmpty) {
                return Center(child: Text("No matching connections found."));
              }
              if (!controller.isSuggestionShowd.value) {
                if (controller.suggestedConnections.isNotEmpty) {
                  suggestedConnectionsDialog(controller: controller);
                }
              }
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "No connections yet.\n start networking by connect from our best suggestions",
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () {
                        suggestedConnectionsDialog(controller: controller);
                      },
                      child: Text('suggestions'),
                    ),
                  ],
                ),
              );
            }

            final connections = controller.filteredConnections;

            return ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: connections.length,
              itemBuilder: (context, index) {
                final user = connections[index];
                // Map fields from profile data
                // Use safe getters for deleted users
                final String name = user.isDeleted
                    ? user.displayName
                    : (user.personalInfo?.firstName != null
                          ? "${user.personalInfo?.firstName} ${user.personalInfo?.lastName ?? ''}"
                          : 'Unknown');

                final String company =
                    user.safeCompanyName ??
                    (user.isDeleted ? '' : 'No Company');

                String imageUrl = user.profileImage != null
                    ? ImageService.getImgUrl(user.profileImage!)
                    : '';

                return user.userId == LocalStorageService().getUserID()
                    ? SizedBox.shrink()
                    : GestureDetector(
                        onTap: () async {
                          if (!user.isProfileAccessible) {
                            Get.snackbar(
                              "Unavailable",
                              "This account is no longer available",
                            );
                            return;
                          }
                          controller.memberProfile.value = user;
                          Get.to(() => MemberProfileView());
                          if (user.userId != null) {
                            final myUid =
                                LocalStorageService().getUserID() ?? '';
                            final myName =
                                user.personalInfo?.firstName ?? 'A user';

                            if (myUid.isNotEmpty) {
                              // Use the new profile view notification method with daily frequency limiting
                              await NotificationService.triggerProfileViewNotification(
                                receiverId: user.userId!,
                                viewingUserId: myUid,
                                senderName: myName,
                              );
                            }
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.symmetric(vertical: 10),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14.0,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              width: 1,
                              color: primaryColor.withValues(alpha: 0.08),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withValues(alpha: 0.04),
                                blurRadius: 12,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            spacing: 12,
                            children: [
                              // Header with Profile and Status Badge
                              Row(
                                children: [
                                  // Profile Image with Badge
                                  Stack(
                                    children: [
                                      Hero(
                                        tag: 'profile-image-${user.userId}',
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          child: SizedBox(
                                            width: 56,
                                            height: 56,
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
                                      ),
                                      // Online Status Badge (optional)
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: Container(
                                          width: 14,
                                          height: 14,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: primaryColor,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: 12.0),
                                  // Name and Details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 4,
                                      children: [
                                        Text(
                                          name,
                                          style: AppTextStyle.boldTextStyle
                                              .copyWith(
                                                fontSize: 16,
                                                color: primaryColor,
                                                letterSpacing: 0.2,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (company.isNotEmpty)
                                          Text(
                                            company,
                                            style: AppTextStyle.regularStyle
                                                .copyWith(
                                                  fontSize: 13,
                                                  color: greyColor,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        if (user.safeCompanyAddress != null)
                                          Text(
                                            user.safeCompanyAddress!,
                                            style: AppTextStyle.regularStyle
                                                .copyWith(
                                                  fontSize: 11,
                                                  color: greyColor.withValues(
                                                    alpha: 0.7,
                                                  ),
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              // Tags/Keywords Section
                              if (user.keywords.isNotEmpty)
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: user.keywords
                                      .take(3)
                                      .map(
                                        (tag) => Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            color: primaryColor.withValues(
                                              alpha: 0.08,
                                            ),
                                          ),
                                          child: Text(
                                            tag,
                                            style: AppTextStyle.regularStyle
                                                .copyWith(
                                                  fontSize: 11,
                                                  color: primaryColor,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              // Action Button
                              SizedBox(height: 4),
                              Obx(() {
                                final isConnected =
                                    controller.isConnected[user.userId!] ??
                                    true;
                                final isCurrentlyConnected =
                                    isConnected &&
                                    controller.isConnected[user.userId!] ==
                                        true;

                                return GestureDetector(
                                  onTap: () {
                                    if (isCurrentlyConnected) {
                                      showConfirmDialog(
                                        title: 'Disconnect',
                                        content:
                                            'Are you sure you want to disconnect from ${name}?',
                                        onConfirm: () {
                                          controller.disconnectUser(
                                            user.userId!,
                                          );
                                        },
                                      );
                                    } else if (user.userId != null) {
                                      controller.connectUserFromConnection(
                                        user,
                                      );
                                    }
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(vertical: 11),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: isCurrentlyConnected
                                          ? primaryColor.withValues(alpha: 0.1)
                                          : primaryColor,
                                    ),
                                    child: Center(
                                      child: Text(
                                        isCurrentlyConnected
                                            ? 'Disconnect'
                                            : 'Connect',
                                        style: AppTextStyle.semiBoldTextStyle
                                            .copyWith(
                                              fontSize: 13,
                                              color: isCurrentlyConnected
                                                  ? primaryColor
                                                  : Colors.white,
                                              letterSpacing: 0.3,
                                            ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      );
                // Container(
                //     margin: EdgeInsets.only(bottom: 12),
                //     padding: EdgeInsets.all(12),
                //     decoration: BoxDecoration(
                //       color: Colors.white,
                //       borderRadius: BorderRadius.circular(12),
                //       border: Border.all(
                //         color: Colors.grey.withValues(alpha: 0.2),
                //       ),
                //       boxShadow: [
                //         BoxShadow(
                //           color: Colors.grey.withValues(alpha: 0.1),
                //           blurRadius: 4,
                //           offset: Offset(0, 2),
                //         ),
                //       ],
                //     ),
                //     child: Row(
                //       children: [
                //         ClipRRect(
                //           borderRadius: BorderRadius.circular(100),
                //           child: SizedBox(
                //             width: 60,
                //             height: 60,
                //             child: Image.network(
                //               imageUrl,
                //               fit: BoxFit.cover,
                //               errorBuilder: (context, error, stackTrace) {
                //                 return Image.asset(
                //                   'assets/images/Rectangle.png',
                //                   fit: BoxFit.cover,
                //                 );
                //               },
                //             ),
                //           ),
                //         ),
                //         SizedBox(width: 12),
                //         Expanded(
                //           child: Column(
                //             crossAxisAlignment: CrossAxisAlignment.start,
                //             children: [
                //               Text(
                //                 name,
                //                 style: TextStyle(
                //                   fontSize: 16,
                //                   fontWeight: FontWeight.bold,
                //                 ),
                //               ),
                //               Text(
                //                 "$title${title.isNotEmpty && company.isNotEmpty ? '\n' : ''}$company",
                //                 style: TextStyle(
                //                   fontSize: 14,
                //                   color: Colors.grey[700],
                //                 ),
                //               ),
                //             ],
                //           ),
                //         ),
                //         PopupMenuButton<String>(
                //           onSelected: (value) async {
                //             if (value == 'set_profile') {
                //               // Show profile selector
                //               Get.bottomSheet(
                //                 Container(
                //                   height: Get.height * 0.5,
                //                   color: Colors.white,
                //                   child: Column(
                //                     children: [
                //                       Padding(
                //                         padding: const EdgeInsets.all(16.0),
                //                         child: Text(
                //                           "Select Profile for $name",
                //                           style: TextStyle(
                //                             fontSize: 18,
                //                             fontWeight: FontWeight.bold,
                //                           ),
                //                         ),
                //                       ),
                //                       Expanded(
                //                         child: FutureBuilder<List<UserProfileModel>>(
                //                           future:
                //                               Get.find<
                //                                     DirectoryController
                //                                   >()
                //                                   .fetchMyProfiles(),
                //                           builder: (context, snapshot) {
                //                             if (!snapshot.hasData) {
                //                               return Center(
                //                                 child:
                //                                     CircularProgressIndicator(),
                //                               );
                //                             }
                //                             final profiles = snapshot.data!;
                //                             return ListView.builder(
                //                               itemCount: profiles.length,
                //                               itemBuilder: (context, index) {
                //                                 final p = profiles[index];
                //                                 return ListTile(
                //                                   leading: CircleAvatar(
                //                                     backgroundImage:
                //                                         p
                //                                                 .personalInfo
                //                                                 ?.profileImage !=
                //                                             null
                //                                         ? FileImage(
                //                                             File(
                //                                               p
                //                                                   .personalInfo!
                //                                                   .profileImage!,
                //                                             ),
                //                                           )
                //                                         : null,
                //                                   ),
                //                                   title: Text(p.cardName),
                //                                   subtitle: Text(
                //                                     "${p.personalInfo?.firstName} ${p.personalInfo?.lastName}",
                //                                   ),
                //                                   onTap: () {
                //                                     Get.find<
                //                                           DirectoryController
                //                                         >()
                //                                         .setP2PProfile(
                //                                           user.userId!,
                //                                           p.profileId!,
                //                                         );
                //                                     Get.back();
                //                                   },
                //                                 );
                //                               },
                //                             );
                //                           },
                //                         ),
                //                       ),
                //                     ],
                //                   ),
                //                 ),
                //               );
                //             } else if (value == 'view_profile') {
                //               controller.memberProfile.value = user;
                //               Get.to(() => MemberProfileView());
                //             }
                //           },
                //           itemBuilder: (context) => [
                //             PopupMenuItem(
                //               value: 'set_profile',
                //               child: Text("Set Profile for this user"),
                //             ),
                //             PopupMenuItem(
                //               value: 'view_profile',
                //               child: Text("View Profile"),
                //             ),
                //           ],
                //         ),
                //       ],
                //     ),
                //   );
              },
            );
          }),
        ),
      ],
    );
  }
}
