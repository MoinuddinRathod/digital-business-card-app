import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_textstyles.dart';

Widget groupRoleBadge({required String role}) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(4),

      color: role == 'Admin'
          ? Colors.lightBlueAccent
          : greyColor.withValues(alpha: 0.5),
    ),
    child: Text(
      role,
      style: AppTextStyle.regularStyle.copyWith(
        fontSize: 12,
        color: Colors.white,
      ),
    ),
  );
}
