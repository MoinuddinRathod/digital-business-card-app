import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../../../core/services/image_service.dart';
import '../../../../utils/app_textstyles.dart';
import '../../../../utils/app_constant.dart';
import '../../../../widgets/template_preview_card.dart';
import '../../demo_templates/demo_template_factory.dart';
import '../../../models/user_profile_model.dart';
import '../../../controllers/profile_setup_controller.dart';

Widget display() {
  final controller = Get.find<ProfileSetupController>();
  final templates = DemoTemplateFactory.getTemplateInfo();

  // Sample profile for template preview
  UserProfileModel getSampleProfile(String templateId) {
    return UserProfileModel(
      personalInfo: PersonalInfo(
        firstName: 'John',
        lastName: 'Doe',
        email: 'john.doe@example.com',
        mobile: ['+1234567890'],
        address: '123 Main St, City',
      ),
      companyInfo: CompanyInfo(
        name: 'Tech Company',
        address: '456 Business Ave',
        phone: [],
      ),
      socialLinks: [
        SocialLinkItem(platform: 'instagram', url: 'https://instagram.com'),
        SocialLinkItem(platform: 'linkedin', url: 'https://linkedin.com'),
      ],
      customization: CardCustomization(
        templateId: templateId,
        fontFamily: controller.selectedFontFamily.value,
        fontColor: controller.selectedFontColor.value,
        primaryColor: controller.selectedPrimaryColor.value,
        accentColor: controller.selectedAccentColor.value,
      ),
    );
  }

  Widget buildColorPalette(String label, RxString colorValue) {
    final List<Color> paletteColors = [
      const Color(0xFFFF0000), // Red
      const Color(0xFF00FF00), // Green
      const Color(0xFF0000FF), // Blue
      const Color(0xFFFFFF00), // Yellow
      const Color(0xFFFF00FF), // Magenta
      const Color(0xFF00FFFF), // Cyan
      const Color(0xFFFFFFFF), // White
      const Color(0xFF000000), // Black
      const Color(0xFF808080), // Gray
      const Color(0xFF2196F3), // Blue
      const Color(0xFF4CAF50), // Green
      const Color(0xFFFF9800), // Orange
      // Add more colors as needed
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyle.mediumTextstyle.copyWith(fontSize: 16)),
        const SizedBox(height: 12),
        Obx(() {
          final currentColor = Color(int.parse(colorValue.value));

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SizedBox(
              height: 30,
              child: ListView.separated(
                padding: EdgeInsets.zero,
                scrollDirection: Axis.horizontal,
                itemCount: paletteColors.length + 1,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: 1.0),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    // Color Picker as first item
                    return GestureDetector(
                      onTap: () {
                        Get.dialog(
                          AlertDialog(
                            title: Text('Select $label'),
                            content: SingleChildScrollView(
                              child: ColorPicker(
                                pickerColor: currentColor,
                                onColorChanged: (color) {
                                  colorValue.value =
                                      '0x${color.value.toRadixString(16).padLeft(8, '0')}';
                                  controller.isTemplateChanged.value = false;
                                },
                                pickerAreaHeightPercent: 0.8,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(),
                                child: Text(DONE.tr),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: currentColor,
                          border: Border.all(
                            color: Colors.grey.shade400,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    );
                  } else {
                    // Predefined color chips
                    final color = paletteColors[index - 1];
                    final isSelected =
                        colorValue.value ==
                        '0x${color.value.toRadixString(16).padLeft(8, '0')}';
                    return GestureDetector(
                      onTap: () {
                        colorValue.value =
                            '0x${color.value.toRadixString(16).padLeft(8, '0')}';
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                          border: Border.all(
                            color: isSelected
                                ? Colors.black
                                : Colors.transparent,
                            width: isSelected ? 3 : 0,
                          ),
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Template Selection
      Text(
        CHOOSE_TEMPLATE.tr,
        style: AppTextStyle.semiBoldTextStyle.copyWith(fontSize: 20),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 220,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: templates.length,
          itemBuilder: (context, index) {
            final template = templates[index];
            return Obx(
              () => SizedBox(
                width: 160,
                child: TemplatePreviewCard(
                  templateId: template['id'] as String,
                  name: template['name'] as String,
                  description: template['description'] as String,
                  isSelected:
                      controller.selectedTemplateId.value == template['id'],
                  onTap: () {
                    controller.selectTemplate(template['id'] as String);
                  },
                  sampleProfile: getSampleProfile(template['id'] as String),
                ),
              ),
            );
          },
        ),
      ),

      const SizedBox(height: 24),

      // Font Settings
      Text(
        FONT_SETTINGS.tr,
        style: AppTextStyle.semiBoldTextStyle.copyWith(fontSize: 20),
      ),
      const SizedBox(height: 16),

      // Font Family selection
      Text(
        FONT_FAMILY.tr,
        style: AppTextStyle.mediumTextstyle.copyWith(fontSize: 16),
      ),
      const SizedBox(height: 12),
      Obx(
        () => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: controller.fontFamilies.map((String font) {
            final isSelected = controller.selectedFontFamily.value == font;
            return GestureDetector(
              onTap: () {
                controller.selectedFontFamily.value = font;
                controller.isTemplateChanged.value = false;
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? Colors.black : Colors.grey.shade300,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
                child: Text(
                  font.replaceAll('_', ' '),
                  style: TextStyle(
                    fontFamily: font,
                    color: isSelected ? Colors.white : Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),

      const SizedBox(height: 24),

      const SizedBox(height: 20),
      const Divider(),
      const SizedBox(height: 16),

      // Color Customization
      Text(
        COLOR_CUSTOMIZATION.tr,
        style: AppTextStyle.semiBoldTextStyle.copyWith(fontSize: 20),
      ),
      const SizedBox(height: 16),

      buildColorPalette('Font Color', controller.selectedFontColor),
      const SizedBox(height: 24),
      buildColorPalette('Primary Color', controller.selectedPrimaryColor),
      const SizedBox(height: 24),
      buildColorPalette('Accent Color', controller.selectedAccentColor),

      const SizedBox(height: 24),

      // Image Upload
      Text(
        UPLOAD_PHOTO.tr,
        style: AppTextStyle.mediumTextstyle.copyWith(fontSize: 16),
      ),
      const SizedBox(height: 12),
      Obx(
        () => GestureDetector(
          onTap: () {
            controller.pickImage();
          },
          child: Container(
            height: 150,
            width: 150,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: controller.profileImagePath.value.isNotEmpty
                ? Image.file(
                    File(controller.profileImagePath.value),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.network(
                        ImageService.getImgUrl(
                          controller.profileImagePath.value,
                        ),
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.camera_alt_outlined, size: 50);
                        },
                      );
                    },
                  )
                : Icon(Icons.camera_alt_outlined, size: 50),
          ),
        ),
      ),
      const SizedBox(height: 24),
    ],
  );
}
