import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/image_service.dart';
import '../../../utils/app_textstyles.dart';
import '../../models/user_profile_model.dart';
import 'dart:io';

/// Template 4: Corporate Elegant (Navy/Gold Theme)
class Template4 extends StatelessWidget {
  final UserProfileModel profile;
  final bool isTemplateChanged;
  final bool isCardView;

  const Template4({
    super.key,
    required this.profile,
    required this.isTemplateChanged,
    required this.isCardView,
  });

  Color get primaryColor {
    if (isTemplateChanged) {
      return const Color.fromARGB(
        255,
        151,
        248,
        5,
      ); // Default for template 4 if changed
    }
    if (profile.customization?.primaryColor != null) {
      return Color(int.parse(profile.customization!.primaryColor!));
    }
    return const Color.fromARGB(
      255,
      151,
      248,
      5,
    ); // Navy (Updated default to match previous commented code?)
    // Note: The previous commented code said Navy was 0xFF1A237E, but implementation returned greenish color?
    // Let's stick to what was there: Color.fromARGB(255, 151, 248, 5)
    // Actually, let's use the one from TemplateFactory info: 0xFF1A237E for Navy
    // But previous code had: const Color.fromARGB(255, 151, 248, 5);
    // I will use 0xFF1A237E to match description "Navy blue"
    // return const Color(0xFF1A237E);
  }

  Color get accentColor {
    if (isTemplateChanged) {
      return const Color.fromARGB(255, 255, 247, 0);
    }
    if (profile.customization?.accentColor != null) {
      return Color(int.parse(profile.customization!.accentColor!));
    }
    return const Color.fromARGB(255, 255, 247, 0); // Gold
  }

  Color get fontColor {
    if (isTemplateChanged) {
      return const Color.fromARGB(255, 33, 33, 33);
    }
    if (profile.customization?.fontColor != null) {
      return Color(int.parse(profile.customization!.fontColor!));
    }
    return const Color.fromARGB(255, 33, 33, 33);
  }

  String get fontFamily {
    if (isTemplateChanged) {
      return 'Inter_18pt-Regular';
    }
    return profile.customization?.fontFamily ?? 'Inter_18pt-Regular';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350,
      margin: EdgeInsets.all(6.0),
      padding: EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: accentColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isCardView)
              Center(
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 2, horizontal: 14.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4.0),
                    color: primaryColor.withValues(alpha: 0.4),
                  ),
                  child: Text(
                    profile.cardName,
                    style: AppTextStyle.boldTextStyle.copyWith(
                      color: fontColor,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            SizedBox(height: 16),
            // Elegant Header
            _buildElegantHeader(),
            SizedBox(height: 16),

            // Personal Contact
            _buildPersonalContact(),
            SizedBox(height: 16),

            // Company Info
            if (profile.companyInfo != null) ...[_buildCompanyInfo()],

            // Additional Locations
            if (profile.additionalLocations != null) ...[
              _buildAdditionalLocations(),
              SizedBox(height: 16),
            ],

            // Products/Services
            if (profile.productsServices != null) ...[_buildProductsServices()],

            // Social Links
            if (profile.socialLinks != null) ...[_buildSocialLinks()],
          ],
        ),
      ),
    );
  }

  Widget _buildElegantHeader() {
    final img = profile.personalInfo?.profileImage ?? '';
    final profileImage = img.isNotEmpty ? ImageService.getImgUrl(img) : '';

    final firstName = profile.personalInfo?.firstName ?? '';
    final lastName = profile.personalInfo?.lastName ?? '';
    final fullName = '$firstName $lastName'.trim();
    final companyName = profile.companyInfo?.name ?? '';

    if (fullName.isEmpty && companyName.isEmpty) return SizedBox.shrink();

    return Container(
      margin: EdgeInsets.all(8),
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: accentColor, width: 2.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: SizedBox(
                width: 80,
                height: 80,
                child:
                    profile.personalInfo?.profileImage != null &&
                        profile.personalInfo!.profileImage!.isNotEmpty
                    ? Image.network(
                        profileImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.file(
                            File(profile.personalInfo!.profileImage!),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                'assets/images/Rectangle.png',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset(
                                    'assets/images/Rectangle.png',
                                    fit: BoxFit.cover,
                                  );
                                },
                              );
                            },
                          );
                        },
                      )
                    : Image.asset(
                        'assets/images/Rectangle.png',
                        fit: BoxFit.cover,
                      ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${profile.personalInfo?.firstName ?? ''} ${profile.personalInfo?.lastName ?? ''}'
                      .trim(),
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (profile.companyInfo?.name != null) ...[
                  SizedBox(height: 4),
                  Text(
                    profile.companyInfo!.name!,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      color: accentColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalContact() {
    final mobile = profile.personalInfo?.mobile;
    final email = profile.personalInfo?.email;
    final address = profile.personalInfo?.address;

    bool hasPhones = mobile != null && mobile.isNotEmpty;
    bool hasEmail = email != null && email.isNotEmpty;
    bool hasAddress = address != null && address.isNotEmpty;

    if (!hasPhones && !hasEmail && !hasAddress) return SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 12,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(width: 5),
            Text(
              'Contact Information',
              style: TextStyle(
                fontFamily: fontFamily,
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),

        if (hasPhones)
          _buildContactRow(
            Icons.phone,
            'Phone',
            profile.personalInfo!.mobile.join(', '),
          ),
        if (hasEmail)
          _buildContactRow(Icons.email, 'Email', profile.personalInfo!.email!),
        if (hasAddress)
          _buildContactRow(
            Icons.location_on,
            'Address',
            profile.personalInfo!.address!,
          ),
      ],
    );
  }

  Widget _buildCompanyInfo() {
    final companyAddress = profile.companyInfo?.address;
    final companyPhone = profile.companyInfo?.phone;
    final companyEmail = profile.companyInfo?.email;

    bool hasCompanyAddress =
        companyAddress != null && companyAddress.isNotEmpty;
    bool hasCompanyPhone = companyPhone != null && companyPhone.isNotEmpty;
    bool hasCompanyEmail = companyEmail != null && companyEmail.isNotEmpty;

    if (!hasCompanyAddress && !hasCompanyPhone && !hasCompanyEmail)
      return SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDivider(),
        SizedBox(height: 16),
        Row(
          children: [
            Container(
              width: 3,
              height: 12,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(width: 8),
            Text(
              'Company Information',
              style: TextStyle(
                fontFamily: fontFamily,
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        if (hasCompanyAddress)
          _buildContactRow(
            Icons.business,
            'Office',
            profile.companyInfo!.address!,
          ),
        if (hasCompanyPhone)
          _buildContactRow(
            Icons.phone_in_talk,
            'Phone',
            profile.companyInfo!.phone!.join(', '),
          ),
        if (hasCompanyEmail)
          _buildContactRow(
            Icons.email_outlined,
            'Email',
            profile.companyInfo!.email!,
          ),
        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildAdditionalLocations() {
    final additionalLocations = profile.additionalLocations;
    if (additionalLocations == null || additionalLocations.isEmpty)
      return SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDivider(),
        SizedBox(height: 16),
        Row(
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Other Locations',
              style: TextStyle(
                fontFamily: fontFamily,
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        ...profile.additionalLocations!.asMap().entries.map((entry) {
          final index = entry.key;
          final location = entry.value;
          return Container(
            margin: EdgeInsets.only(bottom: 16),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Location ${index + 1}',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      color: primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 12),
                if (location.address != null)
                  _buildSimpleInfo(Icons.place, location.address!),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildProductsServices() {
    final productsServices = profile.productsServices;
    if (productsServices == null || productsServices.isEmpty)
      return SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDivider(),
        SizedBox(height: 16),
        Row(
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Products & Services',
              style: TextStyle(
                fontFamily: fontFamily,
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        SizedBox(
          height: 300,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: profile.productsServices!.length,
            itemBuilder: (context, index) {
              final product = profile.productsServices![index];
              return Container(
                width: 140,
                margin: EdgeInsets.only(right: 12),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Image
                      Expanded(
                        flex: 3,
                        child: ClipRRect(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                          child: Image.asset(
                            'assets/images/Rectangle.png',
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  color: Colors.grey[200],
                                  child: Icon(
                                    Icons.image_not_supported,
                                    size: 20,
                                  ),
                                ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Product Name
                              Text(
                                product.name ?? '',
                                style: TextStyle(
                                  fontFamily: fontFamily,
                                  color: fontColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              // Stars
                              Row(
                                children: List.generate(5, (starIndex) {
                                  final isFilled = starIndex < (5).floor();
                                  final isHalf =
                                      starIndex < (5) && (5) % 1 >= 0.5;
                                  return Icon(
                                    isFilled
                                        ? Icons.star
                                        : (isHalf
                                              ? Icons.star_half
                                              : Icons.star_border),
                                    color: Colors.amber,
                                    size: 12,
                                  );
                                }),
                              ),
                              // Price
                              Text(
                                '\$${'15.00'}',
                                style: TextStyle(
                                  fontFamily: fontFamily,
                                  color: primaryColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              // Buy Online Button
                              SizedBox(
                                width: double.infinity,
                                child: Container(
                                  child: Center(
                                    child: Text(
                                      'Buy Online',
                                      style: AppTextStyle.regularStyle.copyWith(
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),

                                  padding: EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primaryColor,

                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSocialLinks() {
    final socialLinks = profile.socialLinks;
    if (socialLinks == null || socialLinks.isEmpty)
      return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDivider(),
        SizedBox(height: 16),
        Row(
          children: [
            Container(
              width: 3,
              height: 12,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(width: 8),
            Text(
              'Connect With Us',
              style: TextStyle(
                fontFamily: fontFamily,
                color: primaryColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: socialLinks.map((item) {
            if (item.url == null || item.url!.isEmpty)
              return const SizedBox.shrink();
            final platformName = item.platform?.capitalizeFirst ?? 'Link';
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: accentColor, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getSocialIcon(item.platform ?? ''),
                    color: accentColor,
                    size: 13,
                  ),
                  SizedBox(width: 8),
                  Text(
                    platformName,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildContactRow(IconData icon, String label, String value) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: fontColor.withValues(alpha: 0.6),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: fontColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleInfo(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 16),
          SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily,
                color: fontColor.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 5,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            accentColor.withValues(alpha: 0.5),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  IconData _getSocialIcon(String platform) {
    switch (platform) {
      case 'instagram':
        return Icons.camera_alt;
      case 'facebook':
        return Icons.facebook;
      case 'twitter':
        return Icons.alternate_email;
      case 'linkedin':
        return Icons.business_center;
      case 'pinterest':
        return Icons.push_pin;
      case 'youtube':
        return Icons.play_arrow;
      case 'tiktok':
        return Icons.video_library;
      case 'website':
        return Icons.language;
      default:
        return Icons.link;
    }
  }
}
