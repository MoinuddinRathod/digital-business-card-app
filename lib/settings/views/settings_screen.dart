import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../auth/controllers/auth_controller.dart';
import '../../utils/app_textstyles.dart';
import '../../widgets/confirm_dialogue.dart';
import 'manage_account/account_info_screen.dart';
import 'manage_visibility/all_cards_screen.dart';
import '../controllers/settings_controller.dart';

class SettingsScreen extends GetView<SettingsController> {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is initialized
    Get.put(SettingsController());
    return _buildSettingsUI(context);
  }

  Widget _buildSettingsUI(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // Card Management Section
                  _buildSectionHeader('Card Management'),

                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ExpansionTile(
                      shape: Border.all(color: Colors.transparent),
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF004D40),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.credit_card,
                          color: Colors.white,
                        ),
                      ),
                      title: const Text(
                        'Manage Cards',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      children: [
                        _accordionItem(
                          title: 'Default Profile',
                          subtitle: 'Visible to everyone',
                          onTap: () {
                            Get.to(() => AllCardsScreen(isFromDefault: true));
                          },
                        ),
                        _accordionItem(
                          title: 'Manage visibility',
                          subtitle: 'Manage visibility of your card',
                          onTap: () {
                            Get.to(() => AllCardsScreen());
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Privacy Settings (expanded)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ExpansionTile(
                      shape: Border.all(color: Colors.transparent),
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF004D40),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.security, color: Colors.white),
                      ),
                      title: const Text(
                        'Privacy Settings',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      children: [
                        // Contact Syncing switch (styled like Notifications)
                        Obx(
                          () => _buildMenuItem(
                            wantPadding: false,
                            icon: Icons.sync,
                            title: 'Contact Syncing',
                            hasSwitch: true,
                            switchValue: controller.contactSyncEnabled.value,
                            isLoading: controller.isSyncing.value,
                            onSwitchChanged: (value) async {
                              await controller.handleContactSyncToggle(value);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Preferences Section
                  _buildSectionHeader('Preferences'),
                  Obx(
                    () => _buildMenuItem(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      hasSwitch: true,
                      switchValue: controller.notificationsEnabled.value,
                      onSwitchChanged: (value) {
                        controller.notificationsEnabled.value = value;
                      },
                    ),
                  ),
                  Obx(
                    () => _buildMenuItem(
                      icon: Icons.dark_mode_outlined,
                      title: 'Dark Theme',
                      hasSwitch: true,
                      switchValue: controller.darkThemeEnabled.value,
                      onSwitchChanged: (value) {
                        controller.darkThemeEnabled.value = value;
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Account & Data Section
                  _buildSectionHeader('Account & Data'),
                  _buildMenuItem(
                    icon: Icons.person_outline,
                    title: 'Account Information',
                    hasTrailing: true,

                    onTap: () {
                      Get.to(() => ManageAccountScreen());
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.cloud_upload_outlined,
                    title: 'Data Backup & Restore',
                    hasTrailing: true,
                  ),

                  const SizedBox(height: 24),
                  // Logout Button
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        showConfirmDialog(
                          title: 'Logout',
                          content: 'Are you sure you want to logout?',
                          onConfirm: () {
                            Get.find<AuthController>().logout();
                          },
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFDBDB),
                        foregroundColor: const Color(0xFFFF4D4D),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Logout',
                        style: AppTextStyle.semiBoldTextStyle.copyWith(
                          fontSize: 16,
                          color: const Color(0xFFE60023),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    bool wantPadding = true,
    required IconData icon,
    required String title,
    bool hasTrailing = false,
    bool hasSwitch = false,
    bool switchValue = false,
    bool isLoading = false,
    ValueChanged<bool>? onSwitchChanged,
    Function()? onTap,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: wantPadding ? 10 : 0,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF004D40),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        trailing: hasSwitch
            ? isLoading
                  ? SizedBox(
                      width: 40,
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.grey[400]!,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: switchValue,
                        onChanged: isLoading ? null : onSwitchChanged,
                        activeThumbColor: const Color(0xFF2196F3),
                        inactiveThumbColor: Colors.grey[400],
                        inactiveTrackColor: Colors.grey[300],
                      ),
                    )
            : hasTrailing
            ? const Icon(Icons.chevron_right, color: Colors.grey, size: 24)
            : null,
        onTap: hasSwitch ? null : onTap,
      ),
    );
  }

  Widget _accordionItem({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}
