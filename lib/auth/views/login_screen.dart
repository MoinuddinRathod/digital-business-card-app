import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import 'on_boarding/basic_info_screen.dart';
import 'on_boarding/on_boarding_screen.dart';
import 'on_boarding/otp_verification_screen.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: controller.pageController,
        scrollBehavior: ScrollBehavior().copyWith(
          physics: NeverScrollableScrollPhysics(),
        ),
        children: [
          OnBoardingScreen(ctr: controller),
          OtpVerificationScreen(ctr: controller),
          BasicInfoScreen(),
        ],
      ),
    );
  }
}
