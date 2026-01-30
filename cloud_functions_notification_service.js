/**
 * Firebase Cloud Function for Sending Push Notifications
 * 
 * Deploy this to Firebase Cloud Functions to enable push notifications
 * even when the app is closed or in background.
 * 
 * Installation:
 * 1. Create a Firebase project with Cloud Functions enabled
 * 2. Install Firebase CLI: npm install -g firebase-tools
 * 3. Initialize Firebase: firebase init functions
 * 4. Replace functions/index.js with this code
 * 5. Deploy: firebase deploy --only functions
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

/**
 * HTTP Callable function to send push notifications
 * 
 * Parameters:
 * - receiverId (string): User ID of the notification recipient
 * - title (string): Notification title
 * - body (string): Notification body
 * - type (string): Notification type (profile_view, new_connection, etc)
 * - senderName (string): Name of the sender
 * - notificationId (string): Optional ID of the Firestore notification document
 */
exports.sendNotification = functions.https.onCall(async (data, context) => {
  // Check authentication
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "User must be authenticated to send notifications"
    );
  }

  const { receiverId, title, body, type, senderName, notificationId } = data;

  // Validate required parameters
  if (!receiverId || !title || !bzody) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Missing required parameters: receiverId, title, body"
    );
  }

  try {
    // Get receiver's FCM token from Firestore
    const receiverDoc = await admin
      .firestore()
      .collection("users")
      .doc(receiverId)
      .get();

    const fcmToken = receiverDoc.data()?.fcmToken;

    if (!fcmToken) {
      console.log(`No FCM token found for user ${receiverId}`);
      return {
        success: false,
        reason: "No FCM token found for receiver",
      };
    }

    // Prepare FCM message
    const message = {
      notification: {
        title: title,
        body: body,
      },
      data: {
        type: type || "notification",
        senderName: senderName || "Unknown User",
        senderId: context.auth.uid,
        notificationId: notificationId || "",
        timestamp: new Date().toISOString(),
      },
      android: {
        priority: "high",
        notification: {
          channelId: "high_importance_channel",
          sound: "default",
          clickAction: "FLUTTER_NOTIFICATION_CLICK",
          tag: type, // Group notifications by type
          color: "#FF6C00", // Orange color for branding
          lightColor: [255, 108, 0, 255], // RGBA format
          defaultSound: true,
          defaultVibrateTimings: true,
          defaultLightSettings: true,
          eventTime: new Date().toISOString(),
        },
        ttl: "3600s", // Message expires in 1 hour
        restrictedPackageName: "com.example.digital_b_card_demo",
      },
      apns: {
        payload: {
          aps: {
            alert: {
              title: title,
              body: body,
            },
            sound: "default",
            badge: 1,
            mutableContent: true,
            contentAvailable: true,
            threadId: type || "notification",
          },
        },
        headers: {
          "apns-priority": "10",
          "apns-collapse-id": type || "notification",
        },
      },
      token: fcmToken,
    };

    // Send the message via Firebase Cloud Messaging
    const messageId = await admin.messaging().send(message);

    console.log(`✅ Notification sent to ${receiverId}`);
    console.log(`   Message ID: ${messageId}`);
    console.log(`   Title: ${title}`);
    console.log(`   Type: ${type}`);

    return {
      success: true,
      messageId: messageId,
      message: "Notification sent successfully",
    };
  } catch (error) {
    console.error("❌ Error sending notification:", error);

    // Return user-friendly error
    if (error.code === "messaging/invalid-registration-token") {
      return {
        success: false,
        reason: "Invalid FCM token - may need re-registration",
      };
    }

    throw new functions.https.HttpsError(
      "internal",
      `Error sending notification: ${error.message}`
    );
  }
});

/**
 * Optional: HTTP Callable function to test notifications
 * 
 * Used for development/testing purposes
 */
exports.testNotification = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "User must be authenticated"
    );
  }

  const userId = context.auth.uid;

  try {
    const userDoc = await admin
      .firestore()
      .collection("users")
      .doc(userId)
      .get();

    const fcmToken = userDoc.data()?.fcmToken;

    if (!fcmToken) {
      return { success: false, message: "No FCM token found" };
    }

    const message = {
      notification: {
        title: "Test Notification",
        body: "This is a test notification from Cloud Functions",
      },
      data: {
        type: "test",
        timestamp: new Date().toISOString(),
      },
      android: {
        priority: "high",
        notification: {
          channelId: "high_importance_channel",
        },
      },
      apns: {
        payload: {
          aps: {
            alert: {
              title: "Test Notification",
              body: "This is a test notification from Cloud Functions",
            },
            sound: "default",
          },
        },
      },
      token: fcmToken,
    };

    const messageId = await admin.messaging().send(message);

    return {
      success: true,
      messageId: messageId,
      message: "Test notification sent",
    };
  } catch (error) {
    console.error("Error sending test notification:", error);
    throw new functions.https.HttpsError("internal", error.message);
  }
});

/**
 * Optional: Scheduled function to clean up old notifications
 * 
 * Runs daily at 2 AM UTC
 */
exports.cleanupOldNotifications = functions.pubsub
  .schedule("0 2 * * *")
  .timeZone("UTC")
  .onRun(async (context) => {
    console.log("Starting notification cleanup...");

    try {
      const thirtyDaysAgo = new Date();
      thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

      // Get all users
      const usersSnapshot = await admin
        .firestore()
        .collection("users")
        .get();

      let totalDeleted = 0;

      // Delete old notifications for each user
      for (const userDoc of usersSnapshot.docs) {
        const userId = userDoc.id;

        const oldNotifications = await admin
          .firestore()
          .collection("users")
          .doc(userId)
          .collection("notifications")
          .where("timestamp", "<", thirtyDaysAgo)
          .get();

        for (const notifDoc of oldNotifications.docs) {
          await notifDoc.ref.delete();
          totalDeleted++;
        }
      }

      console.log(`✅ Cleanup complete. Deleted ${totalDeleted} old notifications`);
      return null;
    } catch (error) {
      console.error("❌ Error during cleanup:", error);
      return null;
    }
  });
