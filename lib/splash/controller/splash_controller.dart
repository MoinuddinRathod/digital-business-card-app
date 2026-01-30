import 'package:get/get.dart';

import '../../core/app_routes.dart';
import '../../core/services/local_storage_service.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    Future.delayed(const Duration(seconds: 2), () {
      print("check if user is logged in: ${checkIfUserIsLoggedIn()}");
      Get.offAllNamed(
        checkIfUserIsLoggedIn()
            ? isDefaultProfilePresent()
                  ? AppRoutes.dashboardScreen
                  : AppRoutes.basicInfoScreen
            : AppRoutes.loginScreen,
      );
    });
  }

  // is default profile present
  bool isDefaultProfilePresent() {
    return LocalStorageService().getDefaultProfileId() != null;
  }

  // check if user is already logged in
  bool checkIfUserIsLoggedIn() {
    return LocalStorageService().isLoggedIn();
  }
}
