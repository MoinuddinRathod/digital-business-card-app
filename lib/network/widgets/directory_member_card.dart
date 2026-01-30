import 'dart:io';

import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_textstyles.dart';
import 'custom_keyword_chip.dart';
import 'social_button.dart';

class DirectoryMemberCard extends StatelessWidget {
  final String name;
  final String title;
  final String location;
  final String? imageUrl;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final VoidCallback? onEmail;
  final List<String> keywords;

  const DirectoryMemberCard({
    super.key,
    required this.name,
    required this.title,
    required this.location,
    this.imageUrl,
    this.onCall,
    this.onChat,
    this.onEmail,
    this.keywords = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(width: 1.2, color: greyColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                minRadius: 35,
                maxRadius: 35,
                backgroundImage: imageUrl != null && imageUrl!.isNotEmpty
                    ? FileImage(File(imageUrl!))
                    : AssetImage('assets/images/Rectangle.png'),
              ),
              SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTextStyle.boldTextStyle.copyWith(
                        fontSize: 18,
                        height: 2,
                      ),
                    ),
                    Text(
                      title,
                      style: AppTextStyle.regularStyle.copyWith(
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    Text(
                      location,
                      style: AppTextStyle.regularStyle.copyWith(
                        fontSize: 12,
                        color: greyColor,
                        height: 1.5,
                      ),
                    ),
                    if (keywords.isNotEmpty) ...[
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: keywords
                            .take(3)
                            .map((k) => customKeywordChip(label: k))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          Divider(color: greyColor.withValues(alpha: 0.1)),
          SizedBox(height: 8.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              socialButton(
                text: 'Call',
                icon: Icons.phone_enabled,
                onTap: onCall ?? () {},
              ),
              socialButton(
                text: 'Chat',
                icon: Icons.message,
                onTap: onChat ?? () {},
              ),
              socialButton(
                text: 'Email',
                icon: Icons.email,
                onTap: onEmail ?? () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
