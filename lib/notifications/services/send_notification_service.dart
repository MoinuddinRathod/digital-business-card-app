// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'get_server_key.dart';

class SendNotificationService {
  /// Send FCM notification using FCM HTTP v1 API
  /// This sends push notifications directly without Cloud Functions
  static Future<bool> sendNotificationUsingApi({
    required String? token,
    required String? title,
    required String? body,
    String? imageUrl,
    Map<String, dynamic>? data,
  }) async {
    // Validate inputs
    if (token == null || token.isEmpty) {
      print('❌ Cannot send notification: FCM token is null or empty');
      return false;
    }

    if (title == null || title.isEmpty) {
      print('⚠️ Warning: Notification title is empty');
    }

    try {
      // Get server key (OAuth 2.0 token)
      String serverKey = await GetServerKey().getServerKeyToken();
      print("✅ Server key obtained");

      // FCM v1 API endpoint
      String url =
          "https://fcm.googleapis.com/v1/projects/digital-business-card-fb59b/messages:send";

      // Headers
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $serverKey',
      };

      // Build message payload
      Map<String, dynamic> message = {
        "message": {
          "token": token,
          "notification": {
            "title": title ?? 'New Notification',
            "body": body ?? '',
            if (imageUrl != null && imageUrl.isNotEmpty) "image": imageUrl,
          },
          "data": data ?? {},
          // Android specific config
          "android": {
            "priority": "high",
            "notification": {
              "channel_id": "high_importance_channel",
              "sound": "default",
              "click_action": "FLUTTER_NOTIFICATION_CLICK",
              if (imageUrl != null && imageUrl.isNotEmpty) "image": imageUrl,
            },
          },
          // iOS specific config
          "apns": {
            "payload": {
              "aps": {
                "alert": {
                  "title": title ?? 'New Notification',
                  "body": body ?? '',
                },
                "sound": "default",
                "badge": 1,
                "mutable-content": 1,
              },
            },
            "fcm_options": {
              if (imageUrl != null && imageUrl.isNotEmpty) "image": imageUrl,
            },
          },
        },
      };

      print('📤 Sending notification to token: ${token.substring(0, 20)}...');

      // Send HTTP POST request
      final http.Response response = await http
          .post(Uri.parse(url), headers: headers, body: jsonEncode(message))
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Notification send timeout');
            },
          );

      // Check response
      if (response.statusCode == 200) {
        print("✅ Notification sent successfully!");
        print("Response: ${response.body}");
        return true;
      } else {
        print("❌ Notification send failed!");
        print("Status code: ${response.statusCode}");
        print("Response: ${response.body}");

        // Handle specific error cases
        _handleFcmError(response);
        return false;
      }
    } catch (e) {
      print("❌ Error sending notification: $e");
      return false;
    }
  }

  /// Handle FCM error responses
  static void _handleFcmError(http.Response response) {
    try {
      final errorData = jsonDecode(response.body);
      final errorCode = errorData['error']?['status'];
      final errorMessage = errorData['error']?['message'];

      switch (errorCode) {
        case 'INVALID_ARGUMENT':
          print('⚠️ Invalid FCM token or malformed request');
          break;
        case 'NOT_FOUND':
          print('⚠️ FCM token not found or unregistered');
          break;
        case 'UNAUTHENTICATED':
          print('⚠️ Authentication failed - check server key');
          break;
        case 'PERMISSION_DENIED':
          print('⚠️ Permission denied - check Firebase project permissions');
          break;
        default:
          print('⚠️ FCM Error: $errorCode - $errorMessage');
      }
    } catch (e) {
      print('⚠️ Could not parse error response');
    }
  }
}
