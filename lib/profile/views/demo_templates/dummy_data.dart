import '../../models/user_profile_model.dart';

class DummyData {
  static final List<ProductService> productsServices = [
    ProductService(name: 'Product Name', description: 'Product Description'),
    ProductService(name: 'Product Name', description: 'Product Description'),
    // Add more for scrolling
    ProductService(name: 'Another Product', description: 'Another Description'),
  ];
  static final List<dynamic> additionalLocations = [
    CompanyLocation(
      address: 'Address',
      latitude: 2000.1,
      longitude: 2000.1,
      email: 'Email@gmail.com',
    ),
    CompanyLocation(
      address: 'Address',
      latitude: 2000.1,
      longitude: 2000.1,
      email: 'Email@gmail.com',
    ),
  ];

  static final List<SocialLinkItem> socialLinks = [
    SocialLinkItem(platform: 'Facebook', url: 'https://www.facebook.com/'),
    SocialLinkItem(platform: 'Instagram', url: 'https://www.instagram.com/'),
    SocialLinkItem(platform: 'Twitter', url: 'https://www.twitter.com/'),
    SocialLinkItem(platform: 'LinkedIn', url: 'https://www.linkedin.com/'),
  ];
}
