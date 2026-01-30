import 'package:flutter/material.dart';
import '../../models/user_profile_model.dart';
import 'demo_template_1.dart';
import 'demo_template_2.dart';
import 'demo_template_3.dart';
import 'demo_template_4.dart';

/// Factory to create business card templates based on selection
class DemoTemplateFactory {
  static Widget buildTemplate({
    required UserProfileModel profile,
    bool isPreview = false,
  }) {
    final templateId = profile.customization?.templateId ?? 'template_1';

    switch (templateId) {
      case 'template_1':
        return DemoTemplate1(isPreview: isPreview);
      case 'template_2':
        return DemoTemplate2(isPreview: isPreview);
      case 'template_3':
        return DemoTemplate3(isPreview: isPreview);
      case 'template_4':
        return DemoTemplate4(isPreview: isPreview);
      default:
        return DemoTemplate1(isPreview: isPreview);
    }
  }

  static List<Map<String, dynamic>> getTemplateInfo() {
    return [
      {
        'id': 'template_1',
        'name': 'Modern Professional',
        'description': 'Black background with green accents',
        'primaryColor': '0xFF8BC34A',
        'backgroundColor': '0xFF000000',
      },
      {
        'id': 'template_2',
        'name': 'Clean Minimal',
        'description': 'White background with blue gradient',
        'primaryColor': '0xFF2196F3',
        'backgroundColor': '0xFFFFFFFF',
      },
      {
        'id': 'template_3',
        'name': 'Creative Gradient',
        'description': 'Purple to orange gradient',
        'primaryColor': '0xFF9C27B0',
        'backgroundColor': '0xFFFF9800',
      },
      {
        'id': 'template_4',
        'name': 'Corporate Elegant',
        'description': 'Navy blue with gold accents',
        'primaryColor': '0xFF1A237E',
        'backgroundColor': '0xFFF5F5F5',
      },
    ];
  }
}
