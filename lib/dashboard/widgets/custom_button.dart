import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_textstyles.dart';

Widget customButton({
  required String text,
  VoidCallback? onTap,
  bool isEdit = false,
  double width = double.infinity,
  double height = 50,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: width,
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: isEdit ? greyColor.withValues(alpha: 0.5) : primaryColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          text,
          style: AppTextStyle.semiBoldTextStyle.copyWith(
            color: isEdit ? primaryColor : Colors.white,
          ),
        ),
      ),
    ),
  );
}
