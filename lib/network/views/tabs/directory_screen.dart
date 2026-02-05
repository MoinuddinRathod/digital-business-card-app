import 'dart:developer';
import 'dart:io';

import 'package:digital_b_card_demo/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/image_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../utils/app_textstyles.dart';
import '../../../widgets/confirm_dialogue.dart';
import '../../../widgets/global_bg.dart';
import '../../controllers/directory_controller.dart';
import '../../controllers/network_controller.dart';
import '../../widgets/social_button.dart';
import '../all_contacts_screen.dart';
import '../directory_activity_screen.dart';
import '../member_profile_view.dart';

class DirectoryScreen extends GetView<DirectoryController> {
  const DirectoryScreen({
    super.key,
    required this.title,
    this.directoryId,
    required this.admins,
  });

  final String title;
  final String? directoryId;
  final List<String> admins;

  @override
  Widget build(BuildContext context) {
    // Load members when screen initializes
    if (directoryId != null) {
      Future.microtask(() {
        controller.fetchDirectoryMembers(directoryId!);
      });
    }

    return Stack(
      children: [
        GlobalBg(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyle.boldTextStyle.copyWith(fontSize: 20),
                ),
                Text(
                  "Directory",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            actions: [
              // Activity Log Button
              if (directoryId != null)
                IconButton(
                  icon: Icon(Icons.history, color: Colors.black),
                  onPressed: () {
                    Get.to(
                      () => DirectoryActivityScreen(
                        directoryId: directoryId!,
                        directoryName: title,
                      ),
                    );
                  },
                ),

              // Options Button - Opens Bottom Sheet
              if (directoryId != null)
                IconButton(
                  icon: Icon(Icons.more_vert, color: Colors.black),
                  onPressed: () {
                    _showDirectoryOptionsBottomSheet(context);
                  },
                ),
            ],
          ),
          body: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: (val) {
                    controller.directorySearchQuery.value = val;
                  },
                  decoration: InputDecoration(
                    hintText: "Search members...",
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

              // Member List
              Expanded(
                child: Obx(() {
                  final profiles = controller.filteredMemberProfiles;
                  if (!controller.isLoadingMembers.value &&
                      profiles.isEmpty &&
                      controller.directorySearchQuery.value.isNotEmpty) {
                    return Center(child: Text("No matching members found."));
                  }

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8.0,
                    ),
                    itemCount: profiles.length,
                    itemBuilder: (context, index) {
                      final profile = profiles[index];

                      // Find member for this profile
                      final member = controller.getMemberByUserId(
                        profile.userId ?? '',
                      );

                      String imageUrl = profile.profileImage != null
                          ? ImageService.getImgUrl(profile.profileImage!)
                          : '';

                      if (member == null) {
                        return SizedBox.shrink(); // Should not happen
                      }

                      // Display logic similar to DirectoryMemberCard
                      return GestureDetector(
                        onTap: () async {
                          if (!profile.isProfileAccessible) {
                            Get.snackbar(
                              "Unavailable",
                              "This account is no longer available",
                            );
                            return;
                          }

                          // Validate profile data before navigation
                          if (profile.userId == null ||
                              profile.userId!.isEmpty) {
                            Get.snackbar(
                              "Error",
                              "Profile data incomplete. Please try again.",
                            );
                            return;
                          }

                          try {
                            final networkController =
                                Get.find<NetworkController>();
                            networkController.memberProfile.value = profile;
                            networkController.trackProfileView(profile.userId!);
                            await Get.to(() => MemberProfileView());
                          } catch (e) {
                            Get.snackbar(
                              "Error",
                              "Unable to open profile. Please try again.",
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
                          child: Column(
                            children: [
                              Row(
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
                                  SizedBox(width: 10.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        LocalStorageService().getUserID() ==
                                                profile.userId
                                            ? Text(
                                                "You",
                                                style: AppTextStyle
                                                    .boldTextStyle
                                                    .copyWith(
                                                      fontSize: 18,
                                                      height: 1.2,
                                                    ),
                                              )
                                            : Text(
                                                profile.isDeleted
                                                    ? profile.displayName
                                                    : "${profile.personalInfo?.firstName ?? ''} ${profile.personalInfo?.lastName ?? ''}",
                                                style: AppTextStyle
                                                    .boldTextStyle
                                                    .copyWith(
                                                      fontSize: 18,
                                                      height: 1.2,
                                                    ),
                                              ),

                                        // ← Role badge here
                                        if (member.role == 'admin')
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 4,
                                              bottom: 2,
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: _getRoleColor(
                                                  member.role,
                                                ).withValues(alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: _getRoleColor(
                                                    member.role,
                                                  ),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Text(
                                                member.role.toUpperCase(),
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: _getRoleColor(
                                                    member.role,
                                                  ),
                                                  height: 1,
                                                  letterSpacing: 0.3,
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (member.role == 'view_only')
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 4,
                                              bottom: 2,
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.withValues(
                                                  alpha: 0.12,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: Colors.grey,
                                                  width: 1,
                                                ),
                                              ),
                                              child: Text(
                                                "VIEW ONLY",
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.grey,
                                                  height: 1,
                                                  letterSpacing: 0.3,
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (profile.safeCompanyName != null)
                                          Text(
                                            profile.safeCompanyName!,
                                            style: AppTextStyle.regularStyle
                                                .copyWith(
                                                  fontSize: 14,
                                                  height: 1.5,
                                                ),
                                          ),
                                        if (profile.safeCompanyAddress != null)
                                          Text(
                                            profile.safeCompanyAddress!,
                                            style: AppTextStyle.regularStyle
                                                .copyWith(
                                                  fontSize: 12,
                                                  color: greyColor,
                                                  height: 1.5,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        // Keywords or other info
                                      ],
                                    ),
                                  ),
                                  // Admin Actions Menu
                                  if (admins.contains(
                                    LocalStorageService().getUserID(),
                                  ))
                                    PopupMenuButton<String>(
                                      icon: Icon(
                                        Icons.more_vert,
                                        size: 20,
                                        color: greyColor,
                                      ),
                                      onSelected: (value) {
                                        if (directoryId == null) return;
                                        if (value == 'make_admin') {
                                          controller.makeAdmin(
                                            directoryId!,
                                            member.userId,
                                          );
                                        } else if (value == 'remove_admin') {
                                          controller.removeAdmin(
                                            directoryId!,
                                            member.userId,
                                          );
                                        } else if (value == 'remove_member') {
                                          showConfirmDialog(
                                            title: '  Remove Member',
                                            content:
                                                'Are you sure you want to remove this member?',
                                            onConfirm: () {
                                              controller.removeMember(
                                                directoryId!,
                                                member.userId,
                                              );
                                            },
                                          );
                                        } else if (value == 'make_view_only') {
                                          controller.makeViewOnly(
                                            directoryId!,
                                            member.userId,
                                          );
                                        } else if (value == 'make_member') {
                                          controller.makeMember(
                                            directoryId!,
                                            member.userId,
                                          );
                                        }
                                      },
                                      itemBuilder: (context) {
                                        return [
                                          if (member.role != 'admin' &&
                                              member.role != 'view_only')
                                            PopupMenuItem(
                                              value: 'make_admin',
                                              child: Text("Make Admin"),
                                            ),

                                          if (member.role != 'admin' &&
                                              member.role != 'view_only')
                                            PopupMenuItem(
                                              value: 'make_view_only',
                                              child: Text("Make View Only"),
                                            ),

                                          if (member.role == 'view_only')
                                            PopupMenuItem(
                                              value: 'make_member',
                                              child: Text("Make Normal Member"),
                                            ),

                                          if (member.role == 'admin' &&
                                              member.userId !=
                                                  LocalStorageService()
                                                      .getUserID()) ...[
                                            PopupMenuItem(
                                              value: 'remove_admin',
                                              child: Text("Remove Admin"),
                                            ),
                                          ],
                                          if (member.userId !=
                                              LocalStorageService().getUserID())
                                            PopupMenuItem(
                                              value: 'remove_member',
                                              child: Text("Remove Member"),
                                            ),
                                        ];
                                      },
                                    ),
                                ],
                              ),
                              Divider(color: greyColor.withValues(alpha: 0.1)),
                              SizedBox(height: 8.0),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  socialButton(
                                    text: 'Call',
                                    icon: Icons.phone_enabled,
                                    onTap: () {
                                      if (!profile.isProfileAccessible) {
                                        Get.snackbar(
                                          "Unavailable",
                                          "This account is no longer available",
                                        );
                                        return;
                                      }
                                      // Implement call
                                    },
                                  ),
                                  socialButton(
                                    text: 'Chat',
                                    icon: Icons.message,
                                    onTap: () {
                                      if (!profile.isProfileAccessible) {
                                        Get.snackbar(
                                          "Unavailable",
                                          "This account is no longer available",
                                        );
                                        return;
                                      }
                                      // Implement chat
                                    },
                                  ),
                                  socialButton(
                                    text: 'Email',
                                    icon: Icons.email,
                                    onTap: () {
                                      if (!profile.isProfileAccessible) {
                                        Get.snackbar(
                                          "Unavailable",
                                          "This account is no longer available",
                                        );
                                        return;
                                      }
                                      // Implement email
                                    },
                                  ),
                                ],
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
        ),
      ],
    );
  }

  void _showProfileSelector(BuildContext context) async {
    // Fetch my profiles
    final profiles = await controller.fetchMyProfiles();

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Select Profile for this Directory",
              style: AppTextStyle.boldTextStyle,
            ),
            SizedBox(height: 16),
            if (profiles.isEmpty)
              Text("No profiles found.")
            else
              ...profiles.map(
                (p) => ListTile(
                  leading: CircleAvatar(
                    backgroundImage: p.personalInfo?.profileImage != null
                        ? FileImage(File(p.personalInfo!.profileImage!))
                        : AssetImage('assets/images/Rectangle.png'),
                  ),
                  title: Text(p.cardName),
                  subtitle: Text(p.personalInfo?.email ?? ""),
                  onTap: () {
                    if (directoryId != null && p.profileId != null) {
                      controller.setDirectoryProfile(
                        directoryId!,
                        p.profileId!,
                      );
                      Get.back();
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Colors.green.shade700;
      case 'member':
        return Colors.grey.shade700;
      case 'view only':
      case 'viewonly':
      case 'view_only':
        return Colors.grey.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  void _showDirectoryOptionsBottomSheet(BuildContext context) {
    final myUserId = LocalStorageService().getUserID();
    final isPastMember = !controller.memberIds.contains(myUserId);
    final isAdmin = admins.contains(myUserId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 15,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(0, 24, 0, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Directory Options',
                      style: AppTextStyle.boldTextStyle.copyWith(
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, size: 20, color: primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              // Options
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  spacing: 12,
                  children: [
                    // Change Profile Button
                    _buildOptionButton(
                      icon: Icons.person,
                      title: 'Set Profile',
                      subtitle: 'Choose profile to display',
                      onTap: () {
                        Navigator.pop(context);
                        _showProfileSelector(context);
                      },
                    ),

                    // Exit Directory Button
                    if (!isPastMember)
                      _buildOptionButton(
                        icon: Icons.exit_to_app,
                        title: 'Exit Directory',
                        subtitle: 'Leave this directory',
                        isDestructive: true,
                        onTap: () {
                          Navigator.pop(context);
                          showConfirmDialog(
                            title: "Exit Directory",
                            content:
                                "Are you sure you want to exit this directory?",
                            onConfirm: () async {
                              await controller.exitDirectory(
                                directoryId!,
                                isAdmin: isAdmin,
                              );
                            },
                          );
                        },
                      ),

                    // Admin Options
                    if (isAdmin && !isPastMember) ...[
                      _buildOptionButton(
                        icon: Icons.group_add,
                        title: 'Add Members',
                        subtitle: 'Invite new members',
                        onTap: () {
                          Navigator.pop(context);
                          Get.to(
                            () => SelectContactsScreen(
                              isAddMembers: true,
                              directoryId: directoryId,
                            ),
                          );
                        },
                      ),
                      _buildOptionButton(
                        icon: Icons.delete_forever,
                        title: 'Delete Directory',
                        subtitle: 'Remove directory permanently',
                        isDestructive: true,
                        onTap: () {
                          Navigator.pop(context);
                          showConfirmDialog(
                            title: "Delete Directory",
                            content:
                                "Are you sure you want to delete this directory?",
                            onConfirm: () async {
                              await controller.deleteDirectory(directoryId!);
                            },
                          );
                        },
                      ),
                    ],

                    // Remove from List Button
                    _buildOptionButton(
                      icon: Icons.remove_circle,
                      title: isPastMember
                          ? 'Remove from List'
                          : 'Delete for Me',
                      subtitle: isPastMember
                          ? 'Remove from your directories'
                          : 'Delete from your list',
                      isDestructive: true,
                      onTap: () {
                        Navigator.pop(context);
                        showConfirmDialog(
                          title: "Confirm",
                          content: isPastMember
                              ? "Remove this directory from your list?"
                              : "Delete this directory for you?",
                          onConfirm: () async {
                            await controller.deleteDirectoryForMe(directoryId!);
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? Colors.red : primaryColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDestructive
                ? [
                    Colors.red.withValues(alpha: 0.05),
                    Colors.red.withValues(alpha: 0.02),
                  ]
                : [
                    color.withValues(alpha: 0.05),
                    color.withValues(alpha: 0.02),
                  ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyle.boldTextStyle.copyWith(
                      fontSize: 15,
                      color: color,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyle.regularStyle.copyWith(
                      fontSize: 12,
                      color: color.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: color.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }
}
