import 'package:flutter/material.dart';
import '../profile/models/user_profile_model.dart';
import '../profile/views/templates/template_factory.dart';

Widget businessCardWidget(
  BuildContext context, {
  int index = 0,
  required UserProfileModel profile,
  bool isTemplateChanged = false,
  bool isCardView = false,
  String? heroTag,
}) {
  return TemplateFactory.buildTemplate(
    profile: profile,
    isTemplateChanged: isTemplateChanged,
    isCardView: isCardView,
    heroTag: heroTag,
  );
}
