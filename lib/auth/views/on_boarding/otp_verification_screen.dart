import 'package:digital_b_card_demo/utils/app_colors.dart';
import 'package:digital_b_card_demo/utils/app_constant.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import '../../../utils/app_textstyles.dart';
import '../../../widgets/global_bg.dart';
import '../../../widgets/primary_button.dart';
import '../../controllers/auth_controller.dart';

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key, required this.ctr});

  final AuthController ctr;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GlobalBg(),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/Layer_1.png', width: 250),
                    SizedBox(height: 50),
                    Image.asset('assets/images/Group 177224.png', width: 170),
                    SizedBox(height: 50),
                    Text(
                      ENTER_6_DIGIT_CODE.tr,
                      style: AppTextStyle.mediumTextstyle,
                    ),
                    SizedBox(height: 18),
                    Obx(
                      () => Pinput(
                        controller: ctr.otpController.value,
                        length: 6,
                        defaultPinTheme: PinTheme(
                          height: 50,
                          width: 50,
                          margin: EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: greyColor.withValues(alpha: 0.09),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 28),
                    Obx(
                      () => PrimaryButton(
                        text: VERIFY.tr,
                        isEnable: ctr.otpController.value.text.length == 4,
                        isLoading: ctr.isLoading.value,
                        onTap: () {
                          if (!(ctr.isLoading.value)) {
                            ctr.verifyOtp();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
