import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Custom snackbar/toast designs for the entire app
class AppSnackbars {
  // Success toast with checkmark (white background)
  static void showSuccess({
    required String message,
    String? title,
    int durationSeconds = 3,
    bool withCheckmark = true,
  }) {
    Get.rawSnackbar(
      messageText: _buildCustomSnackbar(
        message: message,
        backgroundColor: Colors.white,
        iconColor: Colors.green,
        icon: withCheckmark ? Icons.check_circle : null,
      ),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      duration: Duration(seconds: durationSeconds),
      margin: const EdgeInsets.all(16),
    );
  }

  // Error toast with X icon
  static void showError({
    required String message,
    String? title,
    int durationSeconds = 3,
  }) {
    Get.rawSnackbar(
      messageText: _buildCustomSnackbar(
        message: message,
        backgroundColor: const Color(0xFFFFEBEE),
        iconColor: const Color(0xFFE60023),
        icon: Icons.error_outline,
      ),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      duration: Duration(seconds: durationSeconds),
      margin: const EdgeInsets.all(16),
    );
  }

  // Warning toast
  static void showWarning({
    required String message,
    String? title,
    int durationSeconds = 3,
  }) {
    Get.rawSnackbar(
      messageText: _buildCustomSnackbar(
        message: message,
        backgroundColor: const Color(0xFFFFF3E0),
        iconColor: const Color(0xFFF57C00),
        icon: Icons.warning_amber_rounded,
      ),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      duration: Duration(seconds: durationSeconds),
      margin: const EdgeInsets.all(16),
    );
  }

  // Info toast
  static void showInfo({
    required String message,
    String? title,
    int durationSeconds = 3,
  }) {
    Get.rawSnackbar(
      messageText: _buildCustomSnackbar(
        message: message,
        backgroundColor: const Color(0xFFE3F2FD),
        iconColor: const Color(0xFF2196F3),
        icon: Icons.info_outline,
      ),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      duration: Duration(seconds: durationSeconds),
      margin: const EdgeInsets.all(16),
    );
  }

  // Sync/Loading toast
  static void showSyncing({required String message, int durationSeconds = 60}) {
    Get.rawSnackbar(
      messageText: _buildCustomSnackbar(
        message: message,
        backgroundColor: Colors.white,
        iconColor: Colors.grey[600] ?? Colors.grey,
        icon: null,
        showLoading: true,
      ),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      duration: Duration(seconds: durationSeconds),
      margin: const EdgeInsets.all(16),
    );
  }

  // Build custom snackbar widget
  static Widget _buildCustomSnackbar({
    required String message,
    required Color backgroundColor,
    required Color iconColor,
    IconData? icon,
    bool showLoading = false,
  }) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLoading)
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(iconColor),
              ),
            )
          else if (icon != null)
            Icon(icon, color: iconColor, size: 24),
          if (icon != null || showLoading) const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Dismiss any open snackbar
  static void dismiss() {
    if (Get.isSnackbarOpen) {
      Get.closeAllSnackbars();
    }
  }
}
