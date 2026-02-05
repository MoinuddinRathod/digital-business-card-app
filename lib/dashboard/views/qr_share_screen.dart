// QR Share Screen Widget
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../profile/models/user_profile_model.dart';
import '../../widgets/global_bg.dart';

class QRShareScreen extends StatelessWidget {
  final UserProfileModel profile;

  const QRShareScreen({Key? key, required this.profile}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Dummy share link - replace with your actual profile link
    final String shareLink =
        'https://digital-business-card--mayuddinr.replit.app/profile/2';

    return Stack(
      children: [
        GlobalBg(),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                // Header with three dot menu
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(width: 40), // Spacer for centering
                      Text(
                        'SHARING',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                          letterSpacing: 1.2,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.more_horiz, size: 28),
                        onPressed: () {
                          _showOptionsMenu(context, profile, shareLink);
                        },
                      ),
                    ],
                  ),
                ),

                // Card Title
                Text(
                  profile.personalInfo!.firstName ?? 'NETWORKING CARD',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                    letterSpacing: 0.5,
                  ),
                ),

                SizedBox(height: 40),

                // QR Code with purple border
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Color(0xFFE0E0E0), // Purple color like HiHello
                      width: 8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      QrImageView(
                        data: "${profile.userId},${profile.profileId}",
                        version: QrVersions.auto,
                        size: 250.0,
                        backgroundColor: Colors.white,
                      ),
                      // Center logo/icon (optional)
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/images/Group 176603.png',
                            width: 50,
                            height: 50,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),

                // Instruction text
                Text(
                  'Point your camera at the QR code',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w400,
                  ),
                ),

                Spacer(),

                // Share Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40.0),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _shareLink(shareLink);
                    },
                    icon: Icon(
                      Icons.share_outlined,
                      size: 20,
                      color: Colors.white,
                    ),
                    label: Text(
                      'Share',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[400],
                      foregroundColor: Colors.black87,
                      side: BorderSide(color: Colors.grey[300]!, width: 1),
                      padding: EdgeInsets.symmetric(vertical: 16),
                      minimumSize: Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // Bottom Navigation Icons
                Padding(
                  padding: const EdgeInsets.only(bottom: 30.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: Icon(Icons.mail_outline, size: 28),
                        color: Colors.grey[400],
                        onPressed: () {
                          _shareViaEmail(shareLink, profile);
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.qr_code_scanner, size: 28),
                        color: Colors.grey[400],
                        onPressed: () {
                          // Open QR scanner
                          Get.snackbar(
                            'QR Scanner',
                            'QR Scanner functionality',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.chat_bubble_outline, size: 28),
                        color: Colors.grey[400],
                        onPressed: () {
                          _shareViaMessage(shareLink);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Show options menu (three dots)
  void _showOptionsMenu(
    BuildContext context,
    dynamic profile,
    String shareLink,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.download, color: Colors.black87),
              title: Text('Download QR Code'),
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Downloaded',
                  'QR code saved to gallery',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.copy, color: Colors.black87),
              title: Text('Copy Link'),
              onTap: () {
                Clipboard.setData(ClipboardData(text: shareLink));
                Get.back();
                Get.snackbar(
                  'Copied',
                  'Link copied to clipboard',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.edit, color: Colors.black87),
              title: Text('Customize QR Code'),
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Customize',
                  'QR customization coming soon',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Share link using share_plus package
  void _shareLink(String link) {
    Share.share(
      'Check out my digital business card: $link',
      subject: 'My Digital Business Card',
    );
  }

  // Share via email
  void _shareViaEmail(String link, UserProfileModel profile) {
    Share.share(
      'Hi,\n\nHere\'s my digital business card: $link\n\nBest regards,\n${profile.personalInfo?.firstName ?? ""}',
      subject:
          'Digital Business Card - ${profile.personalInfo?.firstName ?? ""}',
    );
  }

  // Share via message
  void _shareViaMessage(String link) {
    Share.share('Check out my digital business card: $link');
  }
}
