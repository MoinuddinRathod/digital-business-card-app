import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/app_textstyles.dart';
import 'dummy_data.dart';

/// Template 3: Creative Gradient (Purple/Orange Theme)
class DemoTemplate3 extends StatelessWidget {
  final bool isPreview;

  const DemoTemplate3({super.key, this.isPreview = false});

  Color get primaryColor {
    return const Color(0xFF9C27B0);
  }

  Color get accentColor {
    return const Color(0xFFFF9800);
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
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(isPreview ? 5 : 8.0),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(isPreview ? 8.0 : 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Personal Info with Floating Card
              _buildFloatingPersonalInfo(),
              SizedBox(height: isPreview ? 5 : 16),
              // Contact Info
              _buildContactCards(),
              SizedBox(height: isPreview ? 5 : 16),

              // Company Info
              _buildSectionCard(title: 'Company', child: _buildCompanyInfo()),
              SizedBox(height: isPreview ? 5 : 16),

              // Additional Locations
              _buildSectionCard(
                title: 'Other Locations',
                child: _buildAdditionalLocations(),
              ),
              SizedBox(height: isPreview ? 5 : 16),

              // Products/Services
              _buildSectionCard(
                title: 'Products & Services',
                child: _buildProductsServices(),
              ),
              SizedBox(height: isPreview ? 5 : 16),

              // Social Links
              _buildSocialLinks(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingPersonalInfo() {
    return Container(
      width: isPreview ? 240 : 340,
      padding: EdgeInsets.all(isPreview ? 5 : 8.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(isPreview ? 5 : 8.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: isPreview ? 5 : 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(isPreview ? 2 : 4.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [primaryColor, accentColor]),
            ),
            child: CircleAvatar(
              minRadius: isPreview ? 10 : 40,
              maxRadius: isPreview ? 10 : 40,
              backgroundImage: AssetImage('assets/images/Rectangle.png'),
            ),
          ),
          SizedBox(height: isPreview ? 5 : 8),
          Text(
            'John Doe',
            style: TextStyle(
              fontFamily: fontFamily,
              color: const Color(0xFF212121),
              fontSize: isPreview ? 5 : 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: isPreview ? 5 : 8),
          Text(
            'example infotech ltd',
            style: TextStyle(
              fontFamily: fontFamily,
              color: const Color(0xFF757575),
              fontSize: isPreview ? 5 : 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildContactCards() {
    return Column(
      children: [
        _buildContactCard(Icons.phone, '123-456-7890'),
        _buildContactCard(Icons.email, 'john@example.com'),
        _buildContactCard(Icons.location_on, '123 Main St, Anytown, USA'),
      ],
    );
  }

  Widget _buildContactCard(IconData icon, String text) {
    return Container(
      margin: EdgeInsets.only(bottom: isPreview ? 5 : 8),
      padding: EdgeInsets.all(isPreview ? 5 : 8.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(isPreview ? 5 : 8.0),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isPreview ? 5 : 8.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [primaryColor, accentColor]),
              borderRadius: BorderRadius.circular(isPreview ? 5 : 8.0),
            ),
            child: Icon(icon, color: Colors.white, size: isPreview ? 5 : 20),
          ),
          SizedBox(width: isPreview ? 5 : 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily,
                color: const Color(0xFF212121),
                fontSize: isPreview ? 5 : 14,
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
      padding: EdgeInsets.all(isPreview ? 5 : 8.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(isPreview ? 5 : 8.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: isPreview ? 2 : 16,
              fontWeight: FontWeight.bold,
              foreground: Paint()
                ..shader = LinearGradient(colors: [primaryColor, accentColor])
                    .createShader(
                      Rect.fromLTWH(
                        0,
                        0,
                        isPreview ? 200 : 300,
                        isPreview ? 20 : 70,
                      ),
                    ),
            ),
          ),
          SizedBox(height: isPreview ? 5 : 8),
          child,
        ],
      ),
    );
  }

  Widget _buildCompanyInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoItem(Icons.business, '123 Main St, Anytown, USA'),
        _buildInfoItem(Icons.phone_in_talk, '123-456-7890'),
        _buildInfoItem(Icons.email_outlined, 'john@example.com'),
      ],
    );
  }

  Widget _buildAdditionalLocations() {
    return Column(
      children: DummyData.additionalLocations.asMap().entries.map((entry) {
        final index = entry.key;
        final location = entry.value;
        return Container(
          margin: EdgeInsets.only(top: index > 0 ? (isPreview ? 2 : 12) : 0),
          padding: EdgeInsets.all(isPreview ? 2 : 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(isPreview ? 2 : 12),
            color: primaryColor.withValues(alpha: isPreview ? 0.05 : 0.1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Location ${index + 1}',
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: primaryColor,
                  fontSize: isPreview ? 2 : 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isPreview ? 2 : 8),
              if (location.address != null)
                _buildInfoItem(Icons.place, location.address!),

              if (location.email != null)
                _buildInfoItem(Icons.email, location.email!),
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

  Widget _buildInfoItem(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isPreview ? 2 : 5),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: isPreview ? 5 : 20),
          SizedBox(width: isPreview ? 2 : 5),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily,
                color: const Color(0xFF212121),
                fontSize: isPreview ? 2 : 14,
              ),
            ),
          ),
        ],
      ),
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
            color: fontColor,
            fontSize: isPreview ? 2 : 22,
            fontWeight: FontWeight.bold,
          ),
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
                horizontal: isPreview ? 5 : 8.0,
                vertical: isPreview ? 2 : 5,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [primaryColor, accentColor]),
                borderRadius: BorderRadius.circular(isPreview ? 5 : 8),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.3),
                    blurRadius: isPreview ? 5 : 8,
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
                    size: isPreview ? 3 : 13,
                  ),
                  SizedBox(width: isPreview ? 2 : 5),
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
