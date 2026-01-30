import 'package:get/get.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../network/controllers/network_controller.dart';
import '../../network/controllers/directory_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DashboardController(), fenix: true);
    Get.lazyPut(() => NetworkController(), fenix: true);
    Get.lazyPut(() => DirectoryController(), fenix: true);
  }
}
