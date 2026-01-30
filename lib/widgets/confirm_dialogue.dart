import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showConfirmDialog({
  required String title,
  String? content,
  String confirmText = "Yes",
  String cancelText = "No",
  Color? confirmColor,
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
}) {
  Get.defaultDialog(
    title: title,
    titleStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    content: content != null
        ? Text(
            content,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          )
        : null,
    radius: 12,
    contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
    confirm: TextButton(
      onPressed: () {
        Get.back(); // close dialog
        onConfirm?.call();
      },
      child: Text(
        confirmText,
        style: TextStyle(
          color: confirmColor ?? Colors.red,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    cancel: TextButton(
      onPressed: () {
        Get.back();
        onCancel?.call();
      },
      child: Text(
        cancelText,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 17,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
  );
}
