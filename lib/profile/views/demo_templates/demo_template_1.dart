import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import '../../../utils/app_textstyles.dart';
import 'dummy_data.dart';

/// Template 1: Modern Professional (Black/Green Theme)
class DemoTemplate1 extends StatelessWidget {
  DemoTemplate1({super.key, this.isPreview = false});

  final bool isPreview;

  Color get primaryColor {
    return Colors.lightGreen;
  }

  Color get fontColor {
    return Colors.white;
  }

  String get fontFamily {
    return 'Inter_18pt-Regular';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isPreview ? 250 : 350,

      margin: EdgeInsets.all(isPreview ? 2.0 : 6.0),
      padding: EdgeInsets.all(isPreview ? 8.0 : 16.0),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(isPreview ? 8.0 : 16),
        border: Border(
          top: BorderSide(color: primaryColor, width: isPreview ? 2 : 5),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Personal Info Section
            _buildPersonalInfo(),
            SizedBox(height: isPreview ? 5 : 16),

            // Contact Info
            _buildContactInfo(),
            SizedBox(height: isPreview ? 5 : 16),

            // Company Info
            _buildCompanyInfo(),
            SizedBox(height: isPreview ? 5 : 16),

            // Additional Locations
            _buildAdditionalLocations(),
            SizedBox(height: isPreview ? 5 : 16),

            // Products/Services
            _buildProductsServices(), SizedBox(height: isPreview ? 5 : 16),

            // Social Links
            _buildSocialLinks(),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfo() {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: primaryColor, width: 2.3),
          ),
          child: CircleAvatar(
            minRadius: isPreview ? 10 : 40,
            maxRadius: isPreview ? 10 : 40,

            backgroundImage: AssetImage('assets/images/Rectangle.png'),
          ),
        ),
        SizedBox(width: isPreview ? 5 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jhon Doe',
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: fontColor,
                  fontSize: isPreview ? 5 : 22,
                  fontWeight: FontWeight.w600,
                ),
              ),

              Text(
                'example infotech ltd',
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: fontColor.withValues(alpha: 0.8),
                  fontSize: isPreview ? 4 : 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactInfo() {
    return Container(
      padding: EdgeInsets.all(isPreview ? 5.0 : 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isPreview ? 5.0 : 16),
        border: Border.all(color: primaryColor, width: isPreview ? 1 : 2.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(Icons.phone, '+91 9656565656'),

          _buildInfoRow(Icons.email, 'example@gmail.com'),

          _buildInfoRow(Icons.location_on, 'example@gmail.com'),
        ],
      ),
    );
  }

  Widget _buildCompanyInfo() {
    return Container(
      padding: EdgeInsets.all(isPreview ? 5.0 : 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isPreview ? 5.0 : 16),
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
              fontSize: isPreview ? 5 : 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: isPreview ? 5 : 16),

          _buildInfoRow(Icons.business, 'example@gmail.com'),

          _buildInfoRow(Icons.phone_in_talk, 'example@gmail.com'),

          _buildInfoRow(Icons.email_outlined, 'example@gmail.com'),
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
            fontSize: isPreview ? 5 : 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: isPreview ? 5 : 16),
        ...DummyData.additionalLocations.map(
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
                  _buildInfoRow(Icons.place, location.address),
                if (location.email != null && location.email!.isNotEmpty)
                  _buildInfoRow(Icons.email, location.email),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialLinks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Connect With Us',
          style: TextStyle(
            fontFamily: fontFamily,
            color: primaryColor,
            fontSize: isPreview ? 5 : 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: isPreview ? 5 : 16),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: DummyData.socialLinks.map((item) {
            if (item.url == null || item.url!.isEmpty)
              return const SizedBox.shrink();
            final platformName = item.platform?.capitalizeFirst ?? 'Link';
            return GestureDetector(
              onTap: () => _launchURL(item.url!),
              child: Container(
                padding: isPreview
                    ? EdgeInsets.symmetric(horizontal: 5, vertical: 5)
                    : EdgeInsets.symmetric(horizontal: 8.0, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(isPreview ? 5.0 : 12),
                  color: Colors.white,
                  border: Border.all(color: Colors.black, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getSocialIcon(item.platform ?? ''),
                      color: Colors.black,
                      size: isPreview ? 5 : 18,
                    ),
                    SizedBox(width: isPreview ? 2 : 8),
                    Text(
                      platformName,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        color: Colors.black,
                        fontSize: isPreview ? 5 : 16,
                        fontWeight: FontWeight.w600,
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

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isPreview ? 2.0 : 4.0),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isPreview ? 2 : 8.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isPreview ? 2 : 8),
              color: primaryColor,
            ),
            child: Icon(icon, size: isPreview ? 5 : 22, color: Colors.black),
          ),
          SizedBox(width: isPreview ? 2 : 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily,
                color: fontColor,
                fontSize: isPreview ? 3 : 14,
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
            fontSize: isPreview ? 2 : 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: isPreview ? 5 : 16),
        SizedBox(
          height: isPreview ? 150 : 300,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: DummyData.productsServices.length,
            itemBuilder: (context, index) {
              final product = DummyData.productsServices[index];
              return Container(
                width: isPreview ? 70 : 140,
                margin: EdgeInsets.only(right: isPreview ? 4 : 12),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(isPreview ? 4 : 8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Image
                      Expanded(
                        flex: 3,
                        child: ClipRRect(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(isPreview ? 4 : 8),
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
                                    size: isPreview ? 8 : 20,
                                  ),
                                ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: EdgeInsets.all(isPreview ? 2 : 8),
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
                                  fontSize: isPreview ? 3 : 12,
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
                                    size: isPreview ? 4 : 12,
                                  );
                                }),
                              ),
                              // Price
                              Text(
                                '\$${'15.00'}',
                                style: TextStyle(
                                  fontFamily: fontFamily,
                                  color: primaryColor,
                                  fontSize: isPreview ? 3 : 14,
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
                                        fontSize: isPreview ? 4 : 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),

                                  padding: EdgeInsets.symmetric(
                                    vertical: isPreview ? 1 : 4,
                                    horizontal: isPreview ? 2 : 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primaryColor,

                                    borderRadius: BorderRadius.circular(
                                      isPreview ? 2 : 4,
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

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
