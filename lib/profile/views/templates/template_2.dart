import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import '../../../core/services/image_service.dart';
import '../../../utils/app_textstyles.dart';
import '../../models/user_profile_model.dart';

/// Template 2: Clean Minimal (White/Blue Theme)
class Template2 extends StatelessWidget {
  final UserProfileModel profile;
  final bool isTemplateChanged;
  final bool isCardView;

  const Template2({
    super.key,
    required this.profile,
    required this.isTemplateChanged,
    required this.isCardView,
  });

  Color get primaryColor {
    if (isTemplateChanged) {
      return Colors.blue;
    }
    return Color(
      int.parse(profile.customization?.primaryColor ?? '0xFF2196F3'),
    );
  }

  Color get fontColor {
    if (isTemplateChanged) {
      return Colors.black;
    }
    return Color(int.parse(profile.customization?.fontColor ?? '0xFF212121'));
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
      width: MediaQuery.of(context).size.width - 20.0,

      padding: EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.0),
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
            // Header with gradient
            if (profile.personalInfo != null) _buildHeader(),
            SizedBox(height: 16),

            // Personal Info
            if (profile.personalInfo != null) _buildPersonalInfo(),
            SizedBox(height: 16),

            // Company Info
            if (profile.companyInfo != null) ...[
              _buildDivider(),
              SizedBox(height: 16),
              _buildCompanyInfo(),
              SizedBox(height: 16),
            ],

            // Additional Locations
            if (profile.additionalLocations != null &&
                profile.additionalLocations!.isNotEmpty) ...[
              _buildDivider(),
              SizedBox(height: 16),
              _buildAdditionalLocations(),
              SizedBox(height: 16),
            ],

            // Products/Services
            if (profile.productsServices != null &&
                profile.productsServices!.isNotEmpty) ...[
              _buildDivider(),
              SizedBox(height: 16),
              _buildProductsServices(),
              SizedBox(height: 16),
            ],

            // Social Links
            if (profile.socialLinks != null &&
                profile.socialLinks!.isNotEmpty) ...[
              _buildDivider(),
              SizedBox(height: 16),
              _buildSocialLinks(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final firstName = profile.personalInfo?.firstName ?? '';
    final lastName = profile.personalInfo?.lastName ?? '';
    final fullName = '$firstName $lastName'.trim();
    final companyName = profile.companyInfo?.name ?? '';
    final img = profile.personalInfo?.profileImage ?? '';
    final profileImage = img.isNotEmpty ? ImageService.getImgUrl(img) : '';

    if (fullName.isEmpty && companyName.isEmpty) return SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, primaryColor.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2.3), // border width
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: primaryColor, width: 2.3),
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
                    if (fullName.isNotEmpty)
                      Text(
                        fullName,
                        style: TextStyle(
                          fontFamily: fontFamily,
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    if (companyName.isNotEmpty)
                      Text(
                        companyName,
                        style: TextStyle(
                          fontFamily: fontFamily,
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfo() {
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
        if (hasPhones)
          ...mobile.map(
            (m) => m.isNotEmpty
                ? _buildContactRow(Icons.phone, 'Phone', m)
                : SizedBox.shrink(),
          ),

        if (hasEmail) _buildContactRow(Icons.email, 'Email', email),

        if (hasAddress) _buildContactRow(Icons.location_on, 'Address', address),
      ],
    );
  }

  Widget _buildCompanyInfo() {
    final address = profile.companyInfo?.address;
    final phones = profile.companyInfo?.phone;
    final email = profile.companyInfo?.email;

    bool hasAddress = address != null && address.isNotEmpty;
    bool hasPhones = phones != null && phones.isNotEmpty;
    bool hasEmail = email != null && email.isNotEmpty;

    if (!hasAddress && !hasPhones && !hasEmail) return SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Company Information',
          style: TextStyle(
            fontFamily: fontFamily,
            color: fontColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        if (hasAddress) _buildContactRow(Icons.business, 'Location', address),

        if (hasPhones)
          ...phones.map(
            (p) => p.isNotEmpty
                ? _buildContactRow(Icons.phone_in_talk, 'Phone', p)
                : SizedBox.shrink(),
          ),

        if (hasEmail) _buildContactRow(Icons.email_outlined, 'Email', email),
      ],
    );
  }

  Widget _buildAdditionalLocations() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Other Locations',
          style: TextStyle(
            fontFamily: fontFamily,
            color: fontColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        ...profile.additionalLocations!.asMap().entries.map((entry) {
          final index = entry.key;
          final location = entry.value;
          return Container(
            margin: EdgeInsets.only(bottom: 8),
            padding: EdgeInsets.all(5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: primaryColor.withValues(alpha: 0.05),
              border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Location ${index + 1}',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: primaryColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),

                if (location.address != null && location.address!.isNotEmpty)
                  _buildContactRow(Icons.place, 'Address', location.address!),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildProductsServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Products & Services',
          style: TextStyle(
            fontFamily: fontFamily,
            color: fontColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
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
      ],
    );
  }

  Widget _buildSocialLinks() {
    final socialLinks = profile.socialLinks!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Connect With Us',
          style: TextStyle(
            fontFamily: fontFamily,
            color: fontColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: socialLinks.map((item) {
            if (item.url == null || item.url!.isEmpty)
              return const SizedBox.shrink();
            final platformName = item.platform?.capitalizeFirst ?? 'Link';
            return GestureDetector(
              onTap: () => _launchURL(item.url!),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: primaryColor, width: 1.8),
                  color: Colors.white,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getSocialIcon(item.platform ?? ''),
                      color: primaryColor,
                      size: 13,
                    ),
                    SizedBox(width: 8),
                    Text(
                      platformName,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        color: primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildContactRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: primaryColor.withValues(alpha: 0.1),
            ),
            child: Icon(icon, size: 20, color: primaryColor),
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

  Widget _buildDivider() {
    return Container(
      height: 5,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            primaryColor.withValues(alpha: 0.3),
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

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
