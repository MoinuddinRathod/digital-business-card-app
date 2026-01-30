import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:get/get.dart';
import '../../network/controllers/network_controller.dart';
import '../../widgets/exit_confirmation_dialogue.dart';
import '../../widgets/global_bg.dart';
import '../controllers/navbar_controller.dart';

class Navbar extends GetWidget<NavbarController> {
  const Navbar({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GlobalBg(),
        PopScope(
          canPop: false, // Always prevent default back behavior
          onPopInvokedWithResult: (didPop, result) async {
            if (!didPop) {
              if (controller.selectedIndex.value != 0) {
                controller.changeIndex(0);
                return;
              }
              // Show dialog when back button is pressed
              final shouldExit = await showDialog<bool>(
                context: context,
                builder: (context) => ExitAppDialog(
                  onExit: () {
                    Navigator.of(context).pop(true); // Return true to exit
                  },
                ),
              );

              // If user confirmed exit, close the app
              if (shouldExit == true) {
                SystemNavigator.pop(); // This actually exits the app
              }
            }
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: Colors.transparent,
            body: Obx(() => controller.uiList[controller.selectedIndex.value]),
            floatingActionButton: FloatingActionButton(
              backgroundColor: Colors.lightGreen,
              child: Icon(Icons.qr_code_scanner, color: Colors.white),
              onPressed: () async {
                if (Get.isRegistered<NetworkController>()) {
                  await Get.find<NetworkController>().scanAndConnect();
                } else {
                  final networkController = Get.put(NetworkController());
                  await networkController.scanAndConnect();
                }
              },
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
            bottomNavigationBar: Obx(
              () => AnimatedBottomNavigationBar.builder(
                itemCount: controller.iconList.length,
                tabBuilder: (int index, bool isActive) {
                  final color = isActive ? Colors.white : Colors.lightGreen;
                  return Icon(
                    controller.iconList[index],
                    size: 24,
                    color: color,
                  );
                },
                gapLocation: GapLocation.center,
                notchMargin: 12.0,
                notchSmoothness: NotchSmoothness.defaultEdge,
                activeIndex: controller.selectedIndex.value,
                onTap: (int index) {
                  controller.changeIndex(index);
                },
                backgroundColor: Colors.black,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
