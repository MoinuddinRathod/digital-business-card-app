import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/app_textstyles.dart';
import 'dummy_data.dart';

/// Template 4: Corporate Elegant (Navy/Gold Theme)
class DemoTemplate4 extends StatelessWidget {
  final bool isPreview;
  DemoTemplate4({super.key, this.isPreview = false});

  Color get primaryColor {
    return const Color.fromARGB(255, 151, 248, 5); // Navy
  }

  Color get accentColor {
    return const Color.fromARGB(255, 255, 247, 0); // Gold
  }

  Color get fontColor {
    return const Color.fromARGB(255, 33, 33, 33);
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
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(isPreview ? 5 : 8.0),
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
            // Elegant Header
            _buildElegantHeader(),
            SizedBox(height: isPreview ? 5 : 16),

            // Personal Contact
            _buildPersonalContact(),
            SizedBox(height: isPreview ? 5 : 16),

            // Company Info
            ...[
              _buildDivider(),
              SizedBox(height: isPreview ? 5 : 16),
              _buildCompanyInfo(),
              SizedBox(height: isPreview ? 5 : 16),
            ],

            // Additional Locations
            ...[
              _buildDivider(),
              SizedBox(height: isPreview ? 5 : 16),
              _buildAdditionalLocations(),
              SizedBox(height: isPreview ? 5 : 16),
            ],

            // Products/Services
            ...[
              _buildDivider(),
              SizedBox(height: isPreview ? 5 : 16),
              _buildProductsServices(),
              SizedBox(height: isPreview ? 5 : 16),
            ],

            // Social Links
            ...[
              _buildDivider(),
              SizedBox(height: isPreview ? 5 : 16),
              _buildSocialLinks(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildElegantHeader() {
    return Container(
      margin: EdgeInsets.all(isPreview ? 5 : 8),
      padding: EdgeInsets.all(isPreview ? 2 : 8),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isPreview ? 5 : 8),
          topRight: Radius.circular(isPreview ? 5 : 8),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isPreview ? 2 : 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: accentColor,
                width: isPreview ? 1 : 2.5,
              ),
            ),
            child: CircleAvatar(
              minRadius: isPreview ? 10 : 40,
              maxRadius: isPreview ? 10 : 40,
              backgroundImage: AssetImage('assets/images/Rectangle.png'),
            ),
          ),
          SizedBox(width: isPreview ? 5 : 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'John Doe'.trim(),
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: Colors.white,
                    fontSize: isPreview ? 5 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isPreview ? 1 : 4),
                Text(
                  'Company Name',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: accentColor,
                    fontSize: isPreview ? 5 : 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalContact() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: isPreview ? 2 : 3,
              height: isPreview ? 5 : 12,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(isPreview ? 1 : 2),
              ),
            ),
            SizedBox(width: isPreview ? 2 : 5),
            Text(
              'Contact Information',
              style: TextStyle(
                fontFamily: fontFamily,
                color: primaryColor,
                fontSize: isPreview ? 5 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: isPreview ? 5 : 16),

        _buildContactRow(Icons.email, 'Email', 'Email@gmail.com'),
        _buildContactRow(Icons.location_on, 'Address', 'Address'),
      ],
    );
  }

  Widget _buildCompanyInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: isPreview ? 2 : 3,
              height: isPreview ? 5 : 12,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(isPreview ? 1 : 2),
              ),
            ),
            SizedBox(width: isPreview ? 5 : 8),
            Text(
              'Company Information',
              style: TextStyle(
                fontFamily: fontFamily,
                color: primaryColor,
                fontSize: isPreview ? 5 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: isPreview ? 5 : 16),
        _buildContactRow(Icons.business, 'Office', 'Address'),
        _buildContactRow(Icons.phone_in_talk, 'Phone', '96455666555'),
        _buildContactRow(Icons.phone_in_talk, 'Phone', '96455666555'),
        _buildContactRow(Icons.email_outlined, 'Email', 'Email@gmail.com'),
      ],
    );
  }

  Widget _buildAdditionalLocations() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: isPreview ? 2 : 4,
              height: isPreview ? 6 : 20,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(isPreview ? 1 : 4),
              ),
            ),
            SizedBox(width: isPreview ? 2 : 12),
            Text(
              'Other Locations',
              style: TextStyle(
                fontFamily: fontFamily,
                color: primaryColor,
                fontSize: isPreview ? 2 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: isPreview ? 5 : 16),
        ...[
          Container(
            margin: EdgeInsets.only(bottom: isPreview ? 5 : 16),
            padding: EdgeInsets.all(isPreview ? 5 : 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(isPreview ? 5 : 12),
              border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isPreview ? 2 : 12,
                    vertical: isPreview ? 2 : 6,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(isPreview ? 2 : 12),
                  ),
                  child: Text(
                    'Location ${1}',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      color: primaryColor,
                      fontSize: isPreview ? 2 : 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: isPreview ? 2 : 12),
                _buildSimpleInfo(Icons.place, 'Address'),
                _buildSimpleInfo(Icons.phone, '96455666555'),
                _buildSimpleInfo(Icons.email, 'Email@gmail.com'),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProductsServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: isPreview ? 2 : 4,
              height: isPreview ? 6 : 20,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(isPreview ? 1 : 4),
              ),
            ),
            SizedBox(width: isPreview ? 2 : 12),
            Text(
              'Products & Services',
              style: TextStyle(
                fontFamily: fontFamily,
                color: primaryColor,
                fontSize: isPreview ? 2 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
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
                                  color: fontColor,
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

  Widget _buildSocialLinks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: isPreview ? 2 : 3,
              height: isPreview ? 5 : 12,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(isPreview ? 1 : 2),
              ),
            ),
            SizedBox(width: isPreview ? 5 : 8),
            Text(
              'Connect With Us',
              style: TextStyle(
                fontFamily: fontFamily,
                color: primaryColor,
                fontSize: isPreview ? 2 : 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: isPreview ? 5 : 16),
        Wrap(
          spacing: isPreview ? 2 : 5,
          runSpacing: isPreview ? 2 : 5,
          children: DummyData.socialLinks.map((item) {
            if (item.url == null || item.url!.isEmpty)
              return const SizedBox.shrink();
            final platformName = item.platform?.capitalizeFirst ?? 'Link';
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: isPreview ? 5 : 8,
                vertical: isPreview ? 2 : 5,
              ),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(isPreview ? 5 : 8),
                border: Border.all(
                  color: accentColor,
                  width: isPreview ? 0.5 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getSocialIcon(item.platform ?? ''),
                    color: accentColor,
                    size: isPreview ? 5 : 13,
                  ),
                  SizedBox(width: isPreview ? 2 : 8),
                  Text(
                    platformName,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      color: Colors.white,
                      fontSize: isPreview ? 2 : 12,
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
      margin: EdgeInsets.only(bottom: isPreview ? 5 : 8),
      padding: EdgeInsets.all(isPreview ? 5 : 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isPreview ? 5 : 8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isPreview ? 5 : 8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(isPreview ? 5 : 8),
            ),
            child: Icon(icon, color: primaryColor, size: isPreview ? 5 : 20),
          ),
          SizedBox(width: isPreview ? 5 : 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: fontColor.withValues(alpha: 0.6),
                    fontSize: isPreview ? 2 : 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: isPreview ? 2 : 8),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: fontColor,
                    fontSize: isPreview ? 2 : 14,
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
      padding: EdgeInsets.symmetric(vertical: isPreview ? 2 : 5),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: isPreview ? 5 : 16),
          SizedBox(width: isPreview ? 2 : 5),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily,
                color: fontColor.withValues(alpha: 0.8),
                fontSize: isPreview ? 2 : 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: isPreview ? 1 : 5,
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
