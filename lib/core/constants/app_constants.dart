// lib/core/constants/app_constants.dart
class AppConstants {
  // Ad Events API (v1.3)
  static const String adEventBaseUrl =
      'https://petropal.ontapke.com/api/v1.3'; // For ad events endpoints
  // News API (v1.2)
  static const String newsBaseUrl =
      'https://petropal.ontapke.com/api/v1.2'; // For news endpoints

  // App Info
  static const String appName = 'PetroPal';
  static const String appVersion = '2.0';

  //API Constants - FINAL CORRECT VERSION
  static const String authBaseUrl =
      'https://petropal.ontapke.com/acc/api'; // For auth endpoints
  static const String profilesBaseUrl =
      'https://petropal.ontapke.com/api/v1'; // For profile endpoints
  static const String baseUrl = 'https://petropal.ontapke.com/acc/api';
  static const String postsBaseUrl =
      'https://petropal.ontapke.com/api/v1.0'; // For post endpoints
  static const String chatBaseUrl =
      'https://petropal.ontapke.com/api/v1.1'; // For chat endpoints

  //static const String authBaseUrl = 'https://petropal.ontapke.com/acc/api';     // For auth endpoints
  //static const String profilesBaseUrl = 'https://petropal.ontapke.com/api/v1';  // For profile endpoints
  //static const String postsBaseUrl = 'https://petropal.ontapke.com/api/v1.0';   // For post endpoints
  //static const String baseUrl = 'https://petropal.ontapke.com/acc/api';
  //static const String chatBaseUrl ='https://petropal.ontapke.com/api/v1.1'; // For chat endpoints

  // Default for auth
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Languages (as per BRD)
  static const List<String> supportedLanguages = [
    'en', // English
    'sw', // Swahili
    'so', // Somali
    'ln', // Lingala
    'fr', // French
  ];

  // Search Constants
  static const int searchHistoryLimit = 10;
  static const int searchResultsPerPage = 20;

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double extraLargePadding = 32.0;

  static const double defaultBorderRadius = 8.0;
  static const double smallBorderRadius = 4.0;
  static const double largeBorderRadius = 12.0;
  static const double extraLargeBorderRadius = 16.0;

  // Icon Sizes
  static const double smallIconSize = 16.0;
  static const double defaultIconSize = 24.0;
  static const double largeIconSize = 32.0;
  static const double extraLargeIconSize = 48.0;

  // Image Sizes
  static const double profileImageSize = 40.0;
  static const double logoSize = 120.0;
  static const double cardImageHeight = 200.0;

  // Feed Constants
  static const int feedItemsPerPage = 15;
  static const int maxImageUpload = 5;

  // Rating Constants
  static const double maxRating = 5.0;
  static const double minRating = 1.0;

  // Validation Constants
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int maxBioLength = 500;
  static const int maxCompanyNameLength = 100;

  // File Size Limits (in bytes)
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxVideoSize = 50 * 1024 * 1024; // 50MB
  static const int maxDocumentSize = 10 * 1024 * 1024; // 10MB

  // Notification Types
  static const String notificationTypeMessage = 'message';
  static const String notificationTypeFollow = 'follow';
  static const String notificationTypeRating = 'rating';
  static const String notificationTypePromotion = 'promotion';
  static const String notificationTypePriceUpdate = 'price_update';

  // User Types
  static const String userTypeNormal = 'normal';
  static const String userTypePremium = 'premium';
  static const String userTypeOMC = 'omc';

  // Product Types
  static const List<String> fuelTypes = [
    'Diesel',
    'Petrol',
    'Kerosene',
    'LPG',
    'Heavy Fuel Oil',
    'Jet Fuel',
  ];

  // Availability Status
  static const String availabilityAvailable = 'available';
  static const String availabilityOutOfStock = 'out_of_stock';
  static const String availabilityComingSoon = 'coming_soon';

  // Transaction Status
  static const String transactionPending = 'pending';
  static const String transactionCompleted = 'completed';
  static const String transactionCancelled = 'cancelled';

  // Error Messages
  static const String networkError =
      'Network connection error. Please check your internet connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unknownError =
      'An unknown error occurred. Please try again.';
  static const String validationError =
      'Please check your input and try again.';

  // Success Messages
  static const String loginSuccess = 'Login successful';
  static const String registrationSuccess = 'Registration successful';
  static const String profileUpdateSuccess = 'Profile updated successfully';
  static const String messageSentSuccess = 'Message sent successfully';

  // Regex Patterns
  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String phonePattern = r'^\+?[1-9]\d{1,14}$';

  // Partners (as per BRD)
  static const List<String> partners = [
    'POAK',
    'PIEA',
    'EPRA',
    'MOPM',
  ];
}
