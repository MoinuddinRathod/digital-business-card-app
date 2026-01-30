import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import '../../../core/services/image_service.dart';
import '../../../utils/app_textstyles.dart';
import '../../models/user_profile_model.dart';
import 'dart:io';

/// Template 3: Creative Gradient (Purple/Orange Theme)
class Template3 extends StatelessWidget {
  final UserProfileModel profile;
  final bool isTemplateChanged;
  final bool isCardView;

  const Template3({
    super.key,
    required this.profile,
    required this.isTemplateChanged,
    required this.isCardView,
  });

  Color get primaryColor {
    if (isTemplateChanged) {
      return const Color(0xFF9C27B0);
    }
    if (profile.customization?.primaryColor != null) {
      return Color(int.parse(profile.customization!.primaryColor!));
    }
    return const Color(0xFF9C27B0);
  }

  Color get accentColor {
    if (isTemplateChanged) {
      return const Color(0xFFFF9800);
    }
    if (profile.customization?.accentColor != null) {
      return Color(int.parse(profile.customization!.accentColor!));
    }
    return const Color(0xFFFF9800);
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
    final mobile = profile.companyInfo?.phone;
    final email = profile.companyInfo?.email;
    final address = profile.companyInfo?.address;

    bool hasPhones = mobile != null && mobile.isNotEmpty;
    bool hasEmail = email != null && email.isNotEmpty;
    bool hasAddress = address != null && address.isNotEmpty;

    return Container(
      width: 350,
      margin: EdgeInsets.all(6.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isCardView)
                Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 2,
                      horizontal: 14.0,
                    ),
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
              // Personal Info with Floating Card
              if (profile.personalInfo != null) ...[
                _buildFloatingPersonalInfo(),
                SizedBox(height: 16),

                // Contact Info
                _buildContactCards(),
                SizedBox(height: 16),
              ],
              // Company Info
              if (hasPhones || hasEmail || hasAddress) ...[
                _buildSectionCard(title: 'Company', child: _buildCompanyInfo()),
                SizedBox(height: 16),
              ],

              // Additional Locations
              if (profile.additionalLocations != null &&
                  profile.additionalLocations!.isNotEmpty) ...[
                _buildSectionCard(
                  title: 'Other Locations',
                  child: _buildAdditionalLocations(),
                ),
                SizedBox(height: 16),
              ],

              // Products/Services
              if (profile.productsServices != null &&
                  profile.productsServices!.isNotEmpty) ...[
                _buildSectionCard(
                  title: 'Products & Services',
                  child: _buildProductsServices(),
                ),
                SizedBox(height: 16),
              ],

              // Social Links
              if (profile.socialLinks != null) ...[_buildSocialLinks()],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingPersonalInfo() {
    final img = profile.personalInfo?.profileImage ?? '';
    final profileImage = img.isNotEmpty ? ImageService.getImgUrl(img) : '';

    final firstName = profile.personalInfo?.firstName ?? '';
    final lastName = profile.personalInfo?.lastName ?? '';
    final fullName = '$firstName $lastName'.trim();

    return Container(
      width: 340,
      padding: EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [primaryColor, accentColor]),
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
          SizedBox(height: 8),
          Text(
            fullName,
            style: TextStyle(
              fontFamily: fontFamily,
              color: const Color(0xFF212121),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (profile.companyInfo?.name != null) ...[
            SizedBox(height: 8),
            Text(
              profile.companyInfo!.name!,
              style: TextStyle(
                fontFamily: fontFamily,
                color: const Color(0xFF757575),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContactCards() {
    final mobile = profile.personalInfo?.mobile;
    final email = profile.personalInfo?.email;
    final address = profile.personalInfo?.address;

    bool hasPhones = mobile != null && mobile.isNotEmpty;
    bool hasEmail = email != null && email.isNotEmpty;
    bool hasAddress = address != null && address.isNotEmpty;

    if (!hasPhones && !hasEmail && !hasAddress) return SizedBox.shrink();
    return Column(
      children: [
        if (hasPhones)
          _buildContactCard(
            Icons.phone,
            profile.personalInfo!.mobile.join(', '),
            'tel:${profile.personalInfo!.mobile.first}',
          ),
        if (hasEmail)
          _buildContactCard(
            Icons.email,
            profile.personalInfo!.email!,
            'mailto:${profile.personalInfo!.email}',
          ),
        if (hasAddress)
          _buildContactCard(
            Icons.location_on,
            profile.personalInfo!.address!,
            null,
          ),
      ],
    );
  }

  Widget _buildContactCard(IconData icon, String text, String? url) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [primaryColor, accentColor]),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily,
                color: const Color(0xFF212121),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      padding: EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              foreground: Paint()
                ..shader = LinearGradient(
                  colors: [primaryColor, accentColor],
                ).createShader(Rect.fromLTWH(0, 0, 300, 70)),
            ),
          ),
          SizedBox(height: 8),
          child,
        ],
      ),
    );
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasAddress)
          _buildInfoItem(Icons.business, profile.companyInfo!.address!),
        if (hasPhone)
          _buildInfoItem(
            Icons.phone_in_talk,
            profile.companyInfo!.phone!.join(', '),
          ),
        if (hasEmail)
          _buildInfoItem(Icons.email_outlined, profile.companyInfo!.email!),
      ],
    );
  }

  Widget _buildAdditionalLocations() {
    return Column(
      children: profile.additionalLocations!.asMap().entries.map((entry) {
        final index = entry.key;
        final location = entry.value;
        return Container(
          margin: EdgeInsets.only(top: index > 0 ? 12 : 0),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: primaryColor.withValues(alpha: 0.1),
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
              if (location.address != null)
                _buildInfoItem(Icons.place, location.address!),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProductsServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                                  padding: EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primaryColor,

                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Buy Online',
                                      style: AppTextStyle.regularStyle.copyWith(
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                    ),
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

  Widget _buildInfoItem(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 20),
          SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily,
                color: const Color(0xFF212121),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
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
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [primaryColor, accentColor]),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getSocialIcon(item.platform ?? ''),
                    color: Colors.white,
                    size: 13,
                  ),
                  SizedBox(width: 5),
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
