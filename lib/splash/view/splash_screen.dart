import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/global_bg.dart';
import '../controller/splash_controller.dart';

class SplashScreen extends GetWidget<SplashController> {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GlobalBg(),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(child: Image.asset('assets/images/Group 176687.png')),
          ),
        ),
      ],
    );
  }
}
