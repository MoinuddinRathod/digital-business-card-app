package com.example.digital_b_card_demo;
import android.content.Context;
import android.content.ContextWrapper;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.BatteryManager;
import android.os.Build;
import android.os.Bundle;
import android.provider.Settings;

import androidx.annotation.NonNull;

import java.util.HashMap;
import java.util.Map;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {

    private static final String CHANNEL =
            "com.example.digital_b_card_demo/device";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // Initialize notification channels for Android 8.0+
        NotificationChannelHelper.createNotificationChannels(this);
    }

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        new MethodChannel(
                flutterEngine.getDartExecutor().getBinaryMessenger(),
                CHANNEL
        ).setMethodCallHandler(
                (call, result) -> {

                    if (call.method.equals("getDeviceId")) {

                        String androidId = Settings.Secure.getString(
                                getContentResolver(),
                                Settings.Secure.ANDROID_ID
                        );
                        result.success(androidId);

                    } else if (call.method.equals("batteryLevel")) {

                        int batteryLevel = getBatteryLevel();
                        result.success(batteryLevel);

                    } else if (call.method.equals("getDeviceInfo")) {

                        Map<String, String> deviceInfo = new HashMap<>();
                        deviceInfo.put("brand", Build.BRAND);
                        deviceInfo.put("model", Build.MODEL);
                        deviceInfo.put("manufacturer", Build.MANUFACTURER);
                        deviceInfo.put("device", Build.DEVICE);
                        deviceInfo.put("product", Build.PRODUCT);
                        deviceInfo.put("hardware", Build.HARDWARE);
                        deviceInfo.put("sdkInt", String.valueOf(Build.VERSION.SDK_INT));
                        deviceInfo.put("release", Build.VERSION.RELEASE);

                        result.success(deviceInfo);

                    } else if (call.method.equals("addTwoNumbers")) {

                        Integer num1 = call.argument("a");
                        Integer num2 = call.argument("b");

                        int sum = (num1 != null ? num1 : 0)
                                + (num2 != null ? num2 : 0);

                        result.success(sum);

                    } else {
                        result.notImplemented();
                    }
                }
        );
    }

    private int getBatteryLevel() {
        int batteryLevel;

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {

            BatteryManager batteryManager =
                    (BatteryManager) getSystemService(Context.BATTERY_SERVICE);
            batteryLevel =
                    batteryManager.getIntProperty(
                            BatteryManager.BATTERY_PROPERTY_CAPACITY
                    );

        } else {

            Intent intent = new ContextWrapper(getApplicationContext())
                    .registerReceiver(
                            null,
                            new IntentFilter(Intent.ACTION_BATTERY_CHANGED)
                    );

            int level = intent.getIntExtra(BatteryManager.EXTRA_LEVEL, -1);
            int scale = intent.getIntExtra(BatteryManager.EXTRA_SCALE, -1);
            batteryLevel = level * 100 / scale;
        }

        return batteryLevel;
    }
}

