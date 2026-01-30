import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/controllers/auth_controller.dart';
import 'core/app_routes.dart';

import 'core/bindings/initial_binding.dart';
import 'core/services/language_service.dart';
import 'firebase_options.dart';
import 'network/services/local_db_service.dart';
import 'notifications/controllers/notification_controller.dart';
import 'notifications/services/notification_service.dart';
import 'utils/app_colors.dart';
import 'utils/app_textstyles.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print("📨 Background message handler: ${message.messageId}");
  print("📨 Message data: ${message.data}");
  if (message.notification != null) {
    print(
      "📨 Notification: ${message.notification?.title} - ${message.notification?.body}",
    );
    // Show local notification even in background
    await NotificationService.showNotificationLocally(
      title: message.notification?.title ?? "Notification",
      body: message.notification?.body ?? "",
      payload: message.data.toString(),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // CRITICAL: Device orientation lock - DO NOT REMOVE
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]).then((
    value,
  ) async {
    await Supabase.initialize(
      url: 'https://nyetobclkiijunrzbutg.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im55ZXRvYmNsa2lpanVucnpidXRnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQ4OTc5NDEsImV4cCI6MjA3MDQ3Mzk0MX0.KKoaLHMRvbWbUDqtxzr3mJ-wccVglsu94YM9s_aeaFQ',
    );
    await DatabaseHelper.instance.database;
    await GetStorage.init();
    Get.put(AuthController(), permanent: true);
    Get.put(NotificationController(), permanent: true);
    runApp(MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Digital B-Card Demo',
      debugShowCheckedModeBanner: false,
      translations: LocalizationService(),
      locale: Get.deviceLocale,
      fallbackLocale: Locale('en', 'US'),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(8),
          ),
          fillColor: greyColor.withValues(alpha: 0.1),
          filled: true,
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(8),
          ),

          hintStyle: AppTextStyle.regularStyle.copyWith(color: greyColor),
          labelStyle: AppTextStyle.regularStyle,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          scrolledUnderElevation: 0.0,
        ),
      ),

      initialRoute: AppRoutes.splashScreen,
      getPages: AppRoutes.pages,
      initialBinding: InitialBinding(),
    );
  }
}
