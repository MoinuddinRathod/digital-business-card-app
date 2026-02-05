import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_textstyles.dart';
import '../../../../utils/app_constant.dart';
import '../../../controllers/profile_setup_controller.dart';
import '../../../models/user_profile_model.dart';

Widget social() {
  final controller = Get.find<ProfileSetupController>();

  final socialOptionDetails = [
    {
      'id': 'instagram',
      'label': 'Instagram',
      'icon': Icons.camera_alt,
      'color': const Color(0xFFE4405F),
      'hint': 'https://instagram.com/yourprofile',
    },
    {
      'id': 'facebook',
      'label': 'Facebook',
      'icon': Icons.facebook,
      'color': const Color(0xFF1877F2),
      'hint': 'https://facebook.com/yourpage',
    },
    {
      'id': 'twitter',
      'label': 'Twitter (X)',
      'icon': Icons.alternate_email,
      'color': const Color(0xFF1DA1F2),
      'hint': 'https://twitter.com/yourhandle',
    },
    {
      'id': 'linkedin',
      'label': 'LinkedIn',
      'icon': Icons.business_center,
      'color': const Color(0xFF0A66C2),
      'hint': 'https://linkedin.com/in/yourprofile',
    },
    {
      'id': 'pinterest',
      'label': 'Pinterest',
      'icon': Icons.push_pin,
      'color': const Color(0xFFE60023),
      'hint': 'https://pinterest.com/yourprofile',
    },
    {
      'id': 'youtube',
      'label': 'YouTube',
      'icon': Icons.play_arrow,
      'color': const Color(0xFFFF0000),
      'hint': 'https://youtube.com/yourchannel',
    },
    {
      'id': 'tiktok',
      'label': 'TikTok',
      'icon': Icons.video_library,
      'color': const Color(0xFF000000),
      'hint': 'https://tiktok.com/@yourprofile',
    },
    {
      'id': 'website',
      'label': 'Website',
      'icon': Icons.language,
      'color': Colors.blueGrey,
      'hint': 'https://yourwebsite.com',
    },
  ];

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Heading
      Text(
        SOCIAL_MEDIA_LINKS.tr,
        style: AppTextStyle.semiBoldTextStyle.copyWith(fontSize: 18),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Center(
          child: Text(
            TAP_TO_ADD_SOCIAL_MEDIA_PROFILES.tr,
            style: AppTextStyle.regularStyle.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      // Active Links List (comes AFTER catalog)
      Obx(() {
        if (controller.socialItems.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              YOUR_SOCIAL_LINKS.tr,
              style: AppTextStyle.mediumTextstyle.copyWith(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            for (int index = 0; index < controller.socialItems.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: _SocialLinkItemWidget(
                  index: index,
                  item: controller.socialItems[index],
                  controller: controller,
                  options: socialOptionDetails,
                ),
              ),
            const SizedBox(height: 8),
          ],
        );
      }),

      // Catalog of available links (Selection chips)
      Text(
        AVAILABLE_PLATFORMS.tr,
        style: AppTextStyle.mediumTextstyle.copyWith(
          fontSize: 14,
          color: Colors.black87,
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: socialOptionDetails.map((option) {
          final id = option['id'] as String;
          final color = option['color'] as Color;
          final label = option['label'] as String;
          final icon = option['icon'] as IconData;

          return ActionChip(
            avatar: Icon(icon, size: 18, color: color),
            label: Text(
              label,
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.normal,
              ),
            ),
            backgroundColor: Colors.white,
            side: BorderSide(color: Colors.grey.shade300),
            onPressed: () {
              controller.addSocialLink(id);
            },
          );
        }).toList(),
      ),

      const SizedBox(height: 24),

      // Info box at the end
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.blue.shade700),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                ENTER_COMPLETE_URLS.tr,
                style: TextStyle(color: Colors.blue.shade900, fontSize: 13),
              ),
            ),
          ],
        ),
      ),

      const SizedBox(height: 24),
    ],
  );
}

// Stateful widget to handle text controller lifecycle properly
class _SocialLinkItemWidget extends StatefulWidget {
  final int index;
  final SocialLinkItem item;
  final ProfileSetupController controller;
  final List<Map<String, dynamic>> options;

  const _SocialLinkItemWidget({
    Key? key,
    required this.index,
    required this.item,
    required this.controller,
    required this.options,
  }) : super(key: key);

  @override
  State<_SocialLinkItemWidget> createState() => _SocialLinkItemWidgetState();
}

class _SocialLinkItemWidgetState extends State<_SocialLinkItemWidget> {
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.item.url);
  }

  @override
  void didUpdateWidget(covariant _SocialLinkItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.url != _textController.text) {
      // Only update if external change (unlikely here but good practice)
      // _textController.text = widget.item.url ?? '';
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    try {
      // Find display details
      final option = widget.options.firstWhere(
        (e) => e['id'] == widget.item.platform,
        orElse: () => <String, Object>{
          'label': widget.item.platform?.capitalizeFirst ?? 'Link',
          'icon': Icons.link,
          'color': Colors.grey,
          'hint': 'https://',
        },
      );

      final label = option['label'] as String;
      final icon = option['icon'] as IconData;
      final color = option['color'] as Color;
      final hint = option['hint'] as String;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      label,
                      style: AppTextStyle.mediumTextstyle.copyWith(
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () =>
                      widget.controller.removeSocialLink(widget.index),
                  icon: const Icon(Icons.close, color: Colors.grey),
                  tooltip: 'Remove',
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              decoration: InputDecoration(
                hintText: hint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
              onChanged: (val) {
                widget.item.url = val;
              },
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
      return const SizedBox.shrink();
    }
  }
}
