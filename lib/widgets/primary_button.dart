import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,

    this.isEnable = true,

    required this.text,
    this.onTap,

    required this.isLoading,
  });

  final String text;
  final bool isEnable;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading || !isEnable ? null : onTap,
      child: Container(
        height: 50,

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isEnable ? primaryColor : primaryColor.withValues(alpha: 0.5),
        ),
        child: Center(
          child: isLoading
              ? CircularProgressIndicator(color: Colors.white)
              : Text(text, style: TextStyle(color: Colors.white, fontSize: 18)),
        ),
      ),
    );
  }
}
