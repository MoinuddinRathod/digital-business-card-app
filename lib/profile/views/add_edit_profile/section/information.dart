import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../utils/app_textstyles.dart';
import '../../../../utils/app_constant.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../controllers/profile_setup_controller.dart';

Widget information() {
  final controller = Get.find<ProfileSetupController>();

  return SingleChildScrollView(
    child: Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Personal Information
          Text(
            PERSONAL_INFORMATION.tr,
            style: AppTextStyle.semiBoldTextStyle.copyWith(fontSize: 18),
          ),
          SizedBox(height: 16),
          Column(
            children: [
              CustomTextField(
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter a card name';
                  }
                  return null;
                },
                label: 'Card name',
                controller: controller.cardNameController,
                hint: 'give good name',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter a first name';
                  }
                  return null;
                },
                label: FIRST_NAME.tr,
                controller: controller.firstNameController,
                hint: ENTER_YOUR_FIRST_NAME.tr,
              ),
              const SizedBox(height: 12),

              CustomTextField(
                label: LAST_NAME.tr,
                controller: controller.lastNameController,
                hint: ENTER_YOUR_LAST_NAME.tr,
              ),
              const SizedBox(height: 12),

              CustomTextField(
                label: MOBILE.tr,
                validator: (value) {
                  if (value!.isNotEmpty && value.length < 10) {
                    return 'Please enter a valid mobile number';
                  }
                  return null;
                },
                controller: controller.mobileController,
                hint: '+1234567890',
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
              ),
              const SizedBox(height: 12),

              CustomTextField(
                label: EMAIL.tr,
                controller: controller.emailController,
                hint: 'your.email@example.com',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),

              CustomTextField(
                label: ADDRESS.tr,
                controller: controller.addressController,
                hint: '123 Main St, City, Country',
                maxLines: 2,
              ),
              const SizedBox(height: 12),
            ],
          ),

          const SizedBox(height: 16),

          // Keywords Section
          Text(
            "Keywords (Tags)",
            style: AppTextStyle.semiBoldTextStyle.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            "Add up to 2 keywords to describe yourself (e.g., Developer, Musician).",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),

          // Keywords Display
          Obx(() {
            return Wrap(
              spacing: 8,
              children: controller.keywords.map((keyword) {
                return Chip(
                  label: Text(keyword),
                  deleteIcon: Icon(Icons.close, size: 18),
                  onDeleted: () => controller.removeKeyword(keyword),
                  backgroundColor: Colors.lightGreen.withValues(alpha: 0.2),
                );
              }).toList(),
            );
          }),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: controller.keywordController,
                  hint: "Enter keyword",
                  label: "Add Keyword",
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.add_circle, color: Colors.lightGreen),
                onPressed: () => controller.addKeyword(),
              ),
            ],
          ),
          const SizedBox(height: 8),

          const SizedBox(height: 16),

          // Company Information
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              COMPANY_INFORMATION.tr,
              style: AppTextStyle.semiBoldTextStyle.copyWith(fontSize: 18),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    CustomTextField(
                      label: COMPANY_NAME.tr,
                      controller: controller.companyNameController,
                      hint: ENTER_COMPANY_NAME.tr,
                    ),
                    const SizedBox(height: 12),

                    CustomTextField(
                      label: COMPANY_ADDRESS.tr,
                      controller: controller.companyAddressController,
                      hint: '456 Business Ave, City, Country',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),

                    CustomTextField(
                      label: COMPANY_EMAIL.tr,
                      controller: controller.companyEmailController,
                      hint: 'info@company.com',

                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),

                    CustomTextField(
                      validator: (value) {
                        if (value!.isNotEmpty && value.length < 10) {
                          return 'Please enter a valid mobile number';
                        }
                        return null;
                      },
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      label: COMPANY_PHONE.tr,
                      controller: controller.companyPhoneController,
                      hint: '+1234567890',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Additional Locations
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              ADDITIONAL_LOCATIONS.tr,
              style: AppTextStyle.semiBoldTextStyle.copyWith(fontSize: 18),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () => controller.addLocation(),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(ADD_LOCATION.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightGreen,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Obx(() {
                      if (controller.companyLocations.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              NO_ADDITIONAL_LOCATIONS_ADDED.tr,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: controller.companyLocations
                            .asMap()
                            .entries
                            .map((entry) {
                              final index = entry.key;
                              return _buildLocationCard(index, controller);
                            })
                            .toList(),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Products & Services
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              PRODUCTS_AND_SERVICES.tr,
              style: AppTextStyle.semiBoldTextStyle.copyWith(fontSize: 18),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () => controller.addProductService(),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(ADD_PRODUCT_SERVICE.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightGreen,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Obx(() {
                      if (controller.productsServices.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              NO_PRODUCTS_SERVICES_ADDED.tr,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: controller.productsServices
                            .asMap()
                            .entries
                            .map((entry) {
                              final index = entry.key;
                              return _buildProductServiceCard(
                                index,
                                controller,
                              );
                            })
                            .toList(),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}

Widget _buildLocationCard(int index, ProfileSetupController controller) {
  final location = controller.companyLocations[index];

  final addressController = TextEditingController(text: location.address);
  final emailController = TextEditingController(text: location.email);

  // Update model when text changes
  addressController.addListener(() {
    location.address = addressController.text;
  });
  emailController.addListener(() {
    location.email = emailController.text;
  });

  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade300),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Location ${index + 1}',
              style: AppTextStyle.mediumTextstyle.copyWith(fontSize: 16),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => controller.removeLocation(index),
            ),
          ],
        ),
        const SizedBox(height: 12),

        CustomTextField(
          label: ADDRESS.tr,
          controller: addressController,
          hint: ENTER_LOCATION_ADDRESS.tr,
          maxLines: 2,
        ),
        const SizedBox(height: 12),
      ],
    ),
  );
}

Widget _buildProductServiceCard(int index, ProfileSetupController controller) {
  final product = controller.productsServices[index];

  final nameController = TextEditingController(text: product.name);
  final keywordsController = TextEditingController(text: product.keywords);
  final descriptionController = TextEditingController(
    text: product.description,
  );
  final linkController = TextEditingController();

  // Update model when text changes
  nameController.addListener(() {
    product.name = nameController.text;
  });
  keywordsController.addListener(() {
    product.keywords = keywordsController.text;
  });
  descriptionController.addListener(() {
    product.description = descriptionController.text;
  });

  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade300),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Product/Service ${index + 1}',
              style: AppTextStyle.mediumTextstyle.copyWith(fontSize: 16),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => controller.removeProductService(index),
            ),
          ],
        ),
        const SizedBox(height: 12),

        CustomTextField(
          label: NAME.tr,
          controller: nameController,
          hint: 'Product/Service name',
        ),
        const SizedBox(height: 12),

        CustomTextField(
          label: KEYWORDS_CATEGORIES.tr,
          controller: keywordsController,
          hint: 'e.g., Technology, Web Development',
        ),
        const SizedBox(height: 12),

        CustomTextField(
          label: DESCRIPTION.tr,
          controller: descriptionController,
          hint: DESCRIBE_YOUR_PRODUCT_SERVICE.tr,
          maxLines: 3,
        ),
        const SizedBox(height: 12),

        // Links section
        Text(
          LINKS.tr,
          style: AppTextStyle.mediumTextstyle.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 8),

        // Display existing links
        if (product.links != null && product.links!.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: product.links!.map((link) {
              return Chip(
                label: Text(
                  link,
                  style: const TextStyle(fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () {
                  product.links!.remove(link);
                  controller.productsServices.refresh();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
        ],

        // Add new link
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: linkController,
                hint: 'https://example.com',
                keyboardType: TextInputType.url,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.lightGreen),
              onPressed: () {
                if (linkController.text.isNotEmpty) {
                  product.links ??= [];
                  product.links!.add(linkController.text);
                  linkController.clear();
                  controller.productsServices.refresh();
                }
              },
            ),
          ],
        ),
      ],
    ),
  );
}
