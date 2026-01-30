import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/profile_setup_controller.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_constant.dart';

class StepImage extends GetView<ProfileSetupController> {
  const StepImage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            MAKE_YOUR_CARD_STAND_OUT.tr,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(ADD_PHOTO_OF_YOURSELF.tr, style: TextStyle(color: Colors.grey)),
          SizedBox(height: 32),

          // Logo Placeholder
          Center(
            child: GestureDetector(
              onTap: () {
                controller.pickImage();
              },
              child: Obx(
                () => Container(
                  height: 300,
                  width: 300,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    border: Border.all(color: Colors.grey[300]!),
                    image: controller.profileImagePath.value.isNotEmpty
                        ? DecorationImage(
                            image: FileImage(
                              File(controller.profileImagePath.value),
                            ),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: controller.profileImagePath.value.isEmpty
                      ? Icon(
                          Icons.camera_alt,
                          size: 40,
                          color: Colors.grey[500],
                        )
                      : null,
                ),
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              UPLOAD_PHOTO.tr,
              style: TextStyle(color: primary, fontWeight: FontWeight.w600),
            ),
          ),

          // CustomTextField(
          //   label: "Company Address",
          //   hint: "Business Park, Sector 1",
          //   controller: controller.companyAddressController,
          // ),
          // SizedBox(height: 20),

          // CustomTextField(
          //   label: "Work Email",
          //   hint: "work@acme.com",
          //   controller: controller.companyEmailController,
          //   keyboardType: TextInputType.emailAddress,
          // ),
          // SizedBox(height: 20),

          // CustomTextField(
          //   label: "Work Phone",
          //   hint: "+1 987 654 3210",
          //   controller: controller.companyPhoneController,
          //   keyboardType: TextInputType.phone,
          // ),
        ],
      ),
    );
  }
}
