import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../dashboard/views/dashboard_screen.dart';
import '../../network/views/network_screen.dart';
import '../../settings/views/settings_screen.dart';
import '../../stats/views/analytics_screen.dart';

class NavbarController extends GetxController {
  // isCanExit flag
  RxBool isCanExit = false.obs;
  // list of icons
  RxList<IconData> iconList = <IconData>[
    Icons.home,
    Icons.people_rounded,
    Icons.stacked_bar_chart,
    Icons.settings,
  ].obs;

  RxList<Widget> uiList = [
    DashboardScreen(),
    NetworkScreen(),
    AnalyticsScreen(),
    SettingsScreen(),
  ].obs;

  var selectedIndex = 0.obs;

  void changeIndex(int index) {
    selectedIndex.value = index;
  }
}
