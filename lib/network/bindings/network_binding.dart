import 'package:get/get.dart';
import '../controllers/network_controller.dart';
import '../controllers/directory_controller.dart';

class NetworkBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => NetworkController());
    Get.lazyPut(() => DirectoryController());
  }
}
