import 'package:digital_b_card_demo/utils/app_colors.dart';
import 'package:flutter/material.dart';

Widget socialButton({
  required String text,
  required IconData icon,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: greyColor.withValues(alpha: 0.1),
      ),
      child: Row(children: [Icon(icon), const SizedBox(width: 8), Text(text)]),
    ),
  );
}
