package com.example.digital_b_card_demo;

import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.content.Context;
import android.os.Build;

public class NotificationChannelHelper {

    /**
     * Creates notification channels for Android 8.0+ (API level 26+)
     * Channels must be created before sending notifications
     */
    public static void createNotificationChannels(Context context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationManager notificationManager =
                    context.getSystemService(NotificationManager.class);

            if (notificationManager == null) {
                return;
            }

            // High Importance Channel (Default)
            NotificationChannel highChannel = new NotificationChannel(
                    "high_importance_channel",
                    "High Priority Notifications",
                    NotificationManager.IMPORTANCE_HIGH
            );
            highChannel.setDescription("Notifications for important updates like new connections");
            highChannel.enableLights(true);
            highChannel.enableVibration(true);
            highChannel.setShowBadge(true);
            notificationManager.createNotificationChannel(highChannel);

            // Default Importance Channel
            NotificationChannel defaultChannel = new NotificationChannel(
                    "default_channel",
                    "General Notifications",
                    NotificationManager.IMPORTANCE_DEFAULT
            );
            defaultChannel.setDescription("General app notifications");
            defaultChannel.enableLights(true);
            defaultChannel.enableVibration(true);
            defaultChannel.setShowBadge(true);
            notificationManager.createNotificationChannel(defaultChannel);

            // Low Importance Channel (Silent)
            NotificationChannel lowChannel = new NotificationChannel(
                    "low_importance_channel",
                    "Low Priority Notifications",
                    NotificationManager.IMPORTANCE_LOW
            );
            lowChannel.setDescription("Low priority app notifications");
            lowChannel.setShowBadge(true);
            notificationManager.createNotificationChannel(lowChannel);
        }
    }
}
