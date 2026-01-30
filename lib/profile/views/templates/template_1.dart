import 'dart:io';

import 'package:flutter/material.dart';

import 'package:get/get.dart';
import '../../../core/services/image_service.dart';
import '../../../utils/app_textstyles.dart';
import '../../models/user_profile_model.dart';

/// Template 1: Modern Professional (Black/Green Theme)
class Template1 extends StatelessWidget {
  Template1({
    super.key,
    required this.profile,

    required this.isTemplateChanged,
    this.isCardView = false,
    this.heroTag,
  });

  final UserProfileModel profile;
  final bool isTemplateChanged;
  final bool isCardView;
  final String? heroTag;

  // ... (properties) ...

  Widget _buildProfileImage(String profileImage) {
    Widget imageWidget = profileImage.isNotEmpty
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
        : Image.asset('assets/images/Rectangle.png', fit: BoxFit.cover);

    return imageWidget;
  }

  Color get primaryColor {
    if (isTemplateChanged) {
      return Colors.lightGreen;
    }
    if (profile.customization?.primaryColor != null) {
      return Color(int.parse(profile.customization!.primaryColor!));
    }
    return Colors.lightGreen;
  }

  Color get fontColor {
    if (isTemplateChanged) {
      return Colors.white;
    }
    if (profile.customization?.fontColor != null) {
      return Color(int.parse(profile.customization!.fontColor!));
    }
    return Colors.white;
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
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border(top: BorderSide(color: primaryColor, width: 5)),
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
            // Personal Info Section
            if (profile.personalInfo != null) ...[
              _buildPersonalInfo(),
              SizedBox(height: 16),

              // Contact Info
              _buildContactInfo(),
              SizedBox(height: 16),
            ],

            // Company Info
            if (profile.companyInfo != null) ...[
              _buildCompanyInfo(),
              SizedBox(height: 16),
            ],

            // Additional Locations
            if (profile.additionalLocations != null &&
                profile.additionalLocations!.isNotEmpty) ...[
              _buildAdditionalLocations(),
              SizedBox(height: 16),
            ],

            // Products/Services
            if (profile.productsServices != null &&
                profile.productsServices!.isNotEmpty) ...[
              _buildProductsServices(),
              SizedBox(height: 16),
            ],

            // Social Links
            if (profile.socialLinks != null) ...[_buildSocialLinks()],
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfo() {
    final firstName = profile.personalInfo?.firstName;
    final lastName = profile.personalInfo?.lastName;
    final fullName = '$firstName $lastName'.trim();
    final img = profile.personalInfo?.profileImage ?? '';
    final profileImage = img.isNotEmpty ? ImageService.getImgUrl(img) : '';

    final companyName = profile.companyInfo?.name;
    final hasCompanyName = companyName != null && companyName.isNotEmpty;

    if (fullName.isEmpty && !hasCompanyName) {
      return const SizedBox.shrink();
    }

    final circleWidget = Container(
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
          child: _buildProfileImage(profileImage),
        ),
      ),
    );

    return Row(
      children: [
        if (heroTag != null)
          Hero(tag: heroTag!, child: circleWidget)
        else
          circleWidget,
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (fullName.isNotEmpty)
                Text(
                  fullName,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: fontColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (hasCompanyName)
                Text(
                  companyName,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: fontColor.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactInfo() {
    print(": : : : : : ::  ---> > > > >${profile.personalInfo!.mobile}");
    bool hasPhones = profile.personalInfo!.mobile.isNotEmpty;
    bool hasEmail =
        profile.personalInfo!.email != null &&
        profile.personalInfo!.email!.isNotEmpty;
    bool hasAddress =
        profile.personalInfo!.address != null &&
        profile.personalInfo!.address!.isNotEmpty;

    print(": : : : : : ::  ---> > > > >${hasPhones} ${hasEmail} ${hasAddress}");
    print(": : : : : : ::  ---> > > > >${profile.personalInfo!.address}");
    if (!hasPhones && !hasEmail && !hasAddress) {
      return SizedBox.shrink();
    } else {
      return Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primaryColor, width: 2.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasPhones) ...[
              ...profile.personalInfo!.mobile.map((mobile) {
                return mobile.isNotEmpty
                    ? _buildInfoRow(Icons.phone, mobile.toString())
                    : const SizedBox.shrink();
              }),
            ],
            if (hasEmail)
              _buildInfoRow(Icons.email, profile.personalInfo!.email!),
            if (hasAddress)
              _buildInfoRow(Icons.location_on, profile.personalInfo!.address!),
          ],
        ),
      );
    }
  }

  Widget _buildCompanyInfo() {
    final hasAddress =
        profile.companyInfo?.address != null &&
        profile.companyInfo!.address!.isNotEmpty;

    final hasEmail =
        profile.companyInfo?.email != null &&
        profile.companyInfo!.email!.isNotEmpty;

    final hasPhone =
        profile.companyInfo?.phone != null &&
        profile.companyInfo!.phone!.isNotEmpty;

    if (!hasPhone && !hasEmail && !hasAddress) {
      return SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: primaryColor.withValues(alpha: 0.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Company',
            style: TextStyle(
              fontFamily: fontFamily,
              color: primaryColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          if (hasAddress)
            _buildInfoRow(Icons.business, profile.companyInfo!.address!),

          if (profile.companyInfo!.phone != null &&
              profile.companyInfo!.phone!.isNotEmpty)
            ...profile.companyInfo!.phone!.map((mobile) {
              return _buildInfoRow(Icons.phone, mobile.toString());
            }),

          if (hasEmail)
            _buildInfoRow(Icons.email_outlined, profile.companyInfo!.email!),
        ],
      ),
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
            color: primaryColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        ...profile.additionalLocations!.map(
          (location) => Container(
            margin: const EdgeInsets.only(bottom: 5),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (location.address != null && location.address!.isNotEmpty)
                  _buildInfoRow(Icons.place, location.address!),
              ],
            ),
          ),
        ),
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
        Text(
          'Connect With Us',
          style: TextStyle(
            fontFamily: fontFamily,
            color: primaryColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: profile.socialLinks!.map((item) {
            if (item.url == null || item.url!.isEmpty)
              return const SizedBox.shrink();
            final platformName = item.platform?.capitalizeFirst ?? 'Link';
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                border: Border.all(color: Colors.black, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getSocialIcon(item.platform ?? ''),
                    color: Colors.black,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    platformName,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      color: Colors.black,
                      fontSize: 16,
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

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: primaryColor,
            ),
            child: Icon(icon, size: 22, color: Colors.black),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily,
                color: fontColor,
                fontSize: 14,
              ),
            ),
          ),
        ],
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

  Widget _buildProductsServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Products & Services',
          style: TextStyle(
            fontFamily: fontFamily,
            color: primaryColor,
            fontSize: 16,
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
                                  color: Colors.black,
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
}
