class AppConstants {
  AppConstants._();

  static const String appName = 'Mila Celebrations';
  static const String tagline = 'PLAN YOUR DREAM EVENT';
  static const String established = 'EST. 2024';

  // Onboarding
  static const List<Map<String, String>> onboardingData = [
    {
      'title': 'Find the Best Vendors',
      'subtitle':
          'Discover top-rated decorators, cake artists, and entertainers near you.',
      'image': 'assets/images/onboarding_1.png',
    },
    {
      'title': 'Plan Every Detail',
      'subtitle':
          'Organize your event timeline, guest list, and budget all in one place.',
      'image': 'assets/images/onboarding_2.png',
    },
    {
      'title': 'Book with Confidence',
      'subtitle':
          'Read reviews, compare prices, and book trusted professionals instantly.',
      'image': 'assets/images/onboarding_3.png',
    },
  ];

  // Categories
  static const List<Map<String, dynamic>> categories = [
    {'name': 'Balloons', 'icon': 'balloons'},
    {'name': 'Cakes', 'icon': 'cakes'},
    {'name': 'Catering', 'icon': 'catering'},
    {'name': 'Decor', 'icon': 'decor'},
    {'name': 'Music', 'icon': 'music'},
    {'name': 'Photo', 'icon': 'photo'},
  ];

  // Popular Services
  static const List<Map<String, dynamic>> popularServices = [
    {'name': 'Photography', 'count': 124, 'icon': 'camera'},
    {'name': 'Live Bands', 'count': 86, 'icon': 'music'},
    {'name': 'Mixology', 'count': 42, 'icon': 'mixology'},
    {'name': 'Venues', 'count': 210, 'icon': 'venue'},
  ];
}
