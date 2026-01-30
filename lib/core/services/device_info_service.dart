import 'dart:developer';

import 'package:flutter/services.dart';

class DeviceInfoService {
  static const platform = MethodChannel(
    'com.example.digital_b_card_demo/device',
  );

  Future<String?> getDeviceId() async {
    try {
      final String? deviceId = await platform.invokeMethod('getDeviceId');
      return deviceId;
    } on PlatformException catch (e) {
      log("Failed to get device ID: '${e.message}'.");
      return null;
    }
  }

  Future<int> getBatteryLevel() async {
    try {
      int batteryLevel = await platform.invokeMethod('batteryLevel');
      return batteryLevel;
    } on PlatformException catch (e) {
      log("error (getting battery level from android : : : : ${e.toString()})");
    }
    return 0;
  }

  // android device info

  Future<Map<dynamic, dynamic>> getDeviceInfo() async {
    String deviceInfo;
    try {
      final result = await platform.invokeMethod('getDeviceInfo');
      deviceInfo =
          'Model: ${result['model']}, OS Version: ${result['release']}';
      return result as Map<dynamic, dynamic>;
      // Access other info from the 'result' map
    } on PlatformException catch (e) {
      deviceInfo = "Failed to get device info: '${e.message}'.";
    }
    log(deviceInfo);
    return {};
  }

  // Ios device info

  Future<Map<dynamic, dynamic>> getIosDeviceInfo() async {
    String deviceInfo;
    try {
      final result = await platform.invokeMethod('getDeviceInfo');
      deviceInfo =
          'Model: ${result['model']}, OS Version: ${result['systemVersion']}';
      return result as Map<dynamic, dynamic>;
      // Access other info from the 'result' map
    } on PlatformException catch (e) {
      deviceInfo = "Failed to get device info: '${e.message}'.";
    }
    log(deviceInfo);
    return {};
  }

  // addition
  Future<int> getTotal(int a, int b) async {
    try {
      final total = await platform.invokeMethod('addTwoNumbers', {
        "a": a,
        "b": b,
      });
      return total;
    } on PlatformException catch (e) {
      log("error (getTotal) : : : :  ::: ${e.toString()}");
    }
    return 0;
  }
}
