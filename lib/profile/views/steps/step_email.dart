import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/app_constant.dart';
import '../../controllers/profile_setup_controller.dart';
import '../../../widgets/custom_text_field.dart';

class StepEmail extends GetView<ProfileSetupController> {
  const StepEmail({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            GREAT_TO_MEET_YOU.tr,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(JUST_FEW_MORE_DETAILS.tr, style: TextStyle(color: Colors.grey)),
          SizedBox(height: 32),

          SizedBox(height: 20),
          CustomTextField(
            label: EMAIL_ADDRESS.tr,
            hint: "john.doe@example.com",
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
