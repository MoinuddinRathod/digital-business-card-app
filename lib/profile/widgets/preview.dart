import 'package:flutter/material.dart';
import '../../utils/app_textstyles.dart';
import '../../widgets/business_card_widget.dart';
import '../../widgets/primary_button.dart';
import '../controllers/profile_setup_controller.dart';
import '../models/user_profile_model.dart';

Widget preview(BuildContext context, ProfileSetupController ctr) {
  return SingleChildScrollView(
    child: Container(
      padding: EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Color(0xFFE9F5E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 2),
      ),
      width: MediaQuery.of(context).size.width,
      child: Column(
        children: [
          Text(
            'Preview',
            style: AppTextStyle.mediumTextstyle.copyWith(fontSize: 20),
          ),
          SizedBox(height: 16.0),
          businessCardWidget(
            context,
            index: int.parse(ctr.selectedTemplateId.value.split('_').last),
            profile:
                ctr.userProfile ??
                UserProfileModel(themeId: ctr.selectedTemplateId.value),
            isTemplateChanged: ctr.isTemplateChanged.value,
          ),
          SizedBox(height: 16.0),
          PrimaryButton(
            text: 'Continue Editing',
            isLoading: false,
            onTap: () {
              ctr.togglePreview();
            },
          ),
        ],
      ),
    ),
  );
}
