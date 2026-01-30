import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_textstyles.dart';

Widget groupInfoChip({required IconData icon, required String label}) {
  return Row(
    children: [
      Icon(icon, size: 16, color: greyColor.withValues(alpha: 0.5)),
      SizedBox(width: 4),
      Text(
        label,
        style: AppTextStyle.regularStyle.copyWith(
          fontSize: 12,
          color: greyColor.withValues(alpha: 0.5),
        ),
      ),
    ],
  );
}
