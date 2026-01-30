import 'package:digital_b_card_demo/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/image_service.dart';
import '../controllers/directory_controller.dart';
import '../../utils/app_textstyles.dart';

class CreateDirectoryScreen extends GetView<DirectoryController> {
  CreateDirectoryScreen({super.key});

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Create Directory", style: AppTextStyle.boldTextStyle),
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Create a new directory to organize your people.",
                style: AppTextStyle.regularStyle.copyWith(color: greyColor),
              ),
              SizedBox(height: 24),

              Text("Directory Name", style: AppTextStyle.boldTextStyle),
              SizedBox(height: 8),
              TextFormField(
                controller: nameController,
                validator: (value) =>
                    value == null || value.isEmpty ? "Required" : null,
                decoration: InputDecoration(
                  hintText: "e.g. Tech Team",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),

              SizedBox(height: 20),

              Text("Short Description", style: AppTextStyle.boldTextStyle),
              SizedBox(height: 8),
              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "What is this directory for?",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),

              SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              controller.createDirectory(
                                nameController.text.trim(),
                                descriptionController.text.trim(),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            "Create Directory",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
              SizedBox(height: 16),
              Text("Selected Profiles", style: AppTextStyle.regularStyle),
              SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8.0,
                  children: controller.selectedProfiles.map((profile) {
                    String imageUrl = profile.personalInfo?.profileImage != null
                        ? ImageService.getImgUrl(
                            profile.personalInfo!.profileImage!,
                          )
                        : '';

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: SizedBox(
                        width: 60,
                        height: 60,
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'assets/images/Rectangle.png',
                              fit: BoxFit.cover,
                            );
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
