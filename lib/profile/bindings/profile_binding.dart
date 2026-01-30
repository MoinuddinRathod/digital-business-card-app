import 'package:get/get.dart';

import '../controllers/profile_setup_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProfileSetupController(), fenix: true);
  }
}
