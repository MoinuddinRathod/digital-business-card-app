import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showIconWarningDialog({
  required String title,
  required String message,
  VoidCallback? onConfirm,
}) {
  Get.dialog(
    AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: const Icon(
        Icons.warning_amber_rounded,
        size: 60,
        color: Colors.orange,
      ),
      title: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.orange,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(message, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
          onPressed: () {
            Get.back();
            onConfirm?.call();
          },
          child: const Text("Got it", style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
    barrierDismissible: false,
  );
}
