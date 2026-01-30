import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_textstyles.dart';

Widget customKeywordChip({required String label}) {
  return Chip(
    label: Text(label, style: AppTextStyle.regularStyle.copyWith(fontSize: 12)),
    padding: EdgeInsets.all(1.0),
    color: WidgetStatePropertyAll(greyColor.withValues(alpha: 0.1)),

    side: BorderSide.none,
    labelStyle: AppTextStyle.regularStyle.copyWith(fontSize: 12),
  );
}
