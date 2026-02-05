import 'package:flutter/material.dart';
import '../profile/models/user_profile_model.dart';
import '../profile/views/demo_templates/demo_template_factory.dart';

/// Mini preview card for template selection
class TemplatePreviewCard extends StatelessWidget {
  final String templateId;
  final String name;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;
  final UserProfileModel sampleProfile;

  const TemplatePreviewCard({
    super.key,
    required this.templateId,
    required this.name,
    required this.description,
    required this.isSelected,
    required this.onTap,
    required this.sampleProfile,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 550,
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.lightGreen : Colors.grey.shade300,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.lightGreen.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            // Template preview
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                width: double.infinity,

                child: SingleChildScrollView(
                  child: DemoTemplateFactory.buildTemplate(
                    profile: sampleProfile,
                    isPreview: true,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
