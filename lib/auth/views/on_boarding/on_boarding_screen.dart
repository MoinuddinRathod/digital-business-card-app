import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../utils/app_constant.dart';

import '../../../utils/app_textstyles.dart';
import '../../../widgets/global_bg.dart';
import '../../../widgets/primary_button.dart';
import '../../controllers/auth_controller.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key, required this.ctr});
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
                child: Form(
                  key: ctr.formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/Layer_1.png', width: 250),
                      SizedBox(height: 50),
                      Image.asset('assets/images/Group 177294.png', width: 200),
                      SizedBox(height: 50),
                      Text(
                        LOG_IN_SIGN_UP_ACCESS_ACCOUNT.tr,
                        style: AppTextStyle.mediumTextstyle,
                      ),
                      SizedBox(height: 18),

                      TextFormField(
                        controller: ctr.phoneController,
                        validator: (value) {
                          if (value!.isEmpty || value.length < 10) {
                            return "Enter a valid phone number";
                          }
                          return null;
                        },
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: InputDecoration(hintText: CONTACT.tr),
                        onChanged: (value) {
                          ctr.isEnable.value = value.isNotEmpty;
                        },
                      ),
                      SizedBox(height: 28),
                      Obx(
                        () => PrimaryButton(
                          isLoading: ctr.isLoading.value,
                          isEnable: ctr.isEnable.value && !ctr.isLoading.value,
                          text: CONTINUE.tr,
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            ctr.onContinuePressed();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
