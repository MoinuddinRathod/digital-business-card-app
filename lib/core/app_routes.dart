import 'package:get/get.dart';

import '../auth/views/login_screen.dart';
import '../auth/views/on_boarding/basic_info_screen.dart';
import '../dashboard/bindings/dashboard_binding.dart';
import '../navbar/bindings/navbar_binding.dart';
import '../navbar/views/navbar.dart';
import '../network/bindings/network_binding.dart';
import '../network/views/network_screen.dart';
import '../profile/views/add_edit_profile/add_edit_profile_screen.dart';
import '../profile/views/setup_profile_first_time.dart';
import '../splash/bindings/splash_binding.dart';
import '../splash/view/splash_screen.dart';
import '../profile/bindings/profile_binding.dart';
import '../stats/bindings/stats_binding.dart';
import '../stats/views/analytics_screen.dart';
import '../notifications/views/notifications_screen.dart';

class AppRoutes {
  // constants for routes
  static const String splashScreen = '/';

  static const String loginScreen = '/login_screen';
  static const String dashboardScreen = '/navbar';
  static const String setupProfileFirstTime = '/setup_profile_first_time';
  static const String addEditProfileScreen = '/add_edit_profile_screen';
  static const String cardViewScreen = '/card_view_screen';
  static const String networkScreen = '/network_screen';
  static const String analyticsScreen = '/analytics_screen';
  static const String basicInfoScreen = '/basic_info_screen';
  static const String notificationsScreen = '/notifications';

  static List<GetPage> pages = [
    GetPage(
      name: splashScreen,
      page: () => SplashScreen(),
      binding: SplashBinding(),
    ),

    GetPage(
      name: loginScreen,
      page: () => LoginScreen(),
      bindings: [ProfileBinding()],
    ),

    GetPage(
      name: basicInfoScreen,
      page: () => BasicInfoScreen(),
      bindings: [ProfileBinding()],
    ),

    GetPage(
      name: setupProfileFirstTime,
      page: () => SetupProfileFirstTime(),
      bindings: [ProfileBinding()],
    ),

    GetPage(
      name: dashboardScreen,
      page: () => Navbar(),
      bindings: [DashboardBinding(), ProfileBinding(), NavbarBinding()],
    ),
    GetPage(
      name: addEditProfileScreen,
      page: () => AddEditProfileScreen(id: ''),
      bindings: [ProfileBinding()],
    ),

    GetPage(
      name: networkScreen,
      page: () => NetworkScreen(),
      bindings: [NetworkBinding()],
    ),

    GetPage(
      name: analyticsScreen,
      page: () => AnalyticsScreen(),
      bindings: [StatsBinding()],
    ),

    GetPage(name: notificationsScreen, page: () => const NotificationsScreen()),
  ];
}
