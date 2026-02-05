import 'package:digital_b_card_demo/dashboard/views/qr_share_screen.dart';
import 'package:digital_b_card_demo/widgets/business_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/local_storage_service.dart';
import '../../profile/controllers/profile_setup_controller.dart';
import '../../profile/views/add_edit_profile/add_edit_profile_screen.dart';
import '../../settings/controllers/manage_visibility_controller.dart';
import '../../settings/views/manage_visibility/manage_visibility_screen.dart';
import '../../widgets/confirm_dialogue.dart';
import '../../widgets/global_bg.dart';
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
                IconButton(
                  icon: const Icon(Icons.more_horiz),
                  onPressed: () {
                    _showProfileOptionsBottomSheet(context);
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
                          profileController.clearControllers();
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

  void _showProfileOptionsBottomSheet(BuildContext context) {
    final isAlreadyDefault = controller.isCurrentSetAsDefault.value;
    final profile = controller.profile.value;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(top: 8, bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Text(
                    profile.cardName ?? "Business Card",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const Divider(height: 1),

                // Set as Default (only show if not already default)
                if (!isAlreadyDefault)
                  _buildTile(
                    icon: Icons.check_circle_outline,
                    title: "Set as Default",
                    subtitle: "Make this your primary profile",
                    color: Colors.green,
                    onTap: () {
                      Navigator.pop(context);
                      controller.setDefaultProfile(profile.profileId!);
                    },
                  ),

                // Manage Visibility (only show if not default)
                if (!isAlreadyDefault)
                  _buildTile(
                    icon: Icons.visibility_outlined,
                    title: "Manage Visibility",
                    subtitle: "Control who can see this card",
                    color: Colors.blue,
                    onTap: () {
                      Navigator.pop(context);
                      Get.to(
                        () => ManageVisibilityScreen(
                          name: profile.cardName,
                          profileId: profile.profileId!,
                        ),
                      );
                    },
                  ),

                // Delete (only show if not default)
                if (!isAlreadyDefault)
                  _buildTile(
                    icon: Icons.delete_outline,
                    title: "Delete",
                    subtitle: "Remove this profile permanently",
                    color: Colors.red,
                    onTap: () {
                      Navigator.pop(context);
                      showConfirmDialog(
                        title: 'Delete Profile',
                        content:
                            'Are you sure you want to delete this profile?',
                        onConfirm: () {
                          Get.back();
                          controller.deleteProfile(profile.profileId!);
                        },
                      );
                    },
                  ),

                // Duplicate (always show)
                _buildTile(
                  icon: Icons.copy_outlined,
                  title: "Duplicate",
                  subtitle: "Create a copy of this profile",
                  color: const Color.fromARGB(255, 21, 16, 16),
                  onTap: () async {
                    Navigator.pop(context);
                    final profileController =
                        Get.find<ProfileSetupController>();
                    profileController.clearControllers();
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
                  },
                ),

                const SizedBox(height: 16),
                // Cancel button
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        "Cancel",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper method for consistent list tile style
  Widget _buildTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Color? color,
    VoidCallback? onTap,
    bool enabled = true,
  }) {
    final textColor = enabled ? (color ?? Colors.black87) : Colors.grey[500]!;
    return ListTile(
      enabled: enabled,
      leading: Icon(icon, color: textColor),
      title: Text(
        title,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            )
          : null,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    );
  }

  // Show QR Code Share Screen
  void _showQRShareScreen(BuildContext context) {
    Get.to(
      () => QRShareScreen(profile: controller.profile.value),
      transition: Transition.downToUp,
      duration: Duration(milliseconds: 300),
    );
  }
}
