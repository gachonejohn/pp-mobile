/// Authentication specific constants that extend the main app constants
/// Uses different names to avoid conflicts with existing AppConstants
class AuthConstants {
  // Base URL Configuration - FIXED
  // Base URL Configuration - FIXED to match Django structure
  static const String authBaseUrl = 'https://petropal.ontapke.com/acc/api';

  // API Endpoints - Authentication specific (relative paths)
  static const String authBaseEndpoint = '/auth';
  static const String registerEndpoint = '/register/';
  static const String loginEndpoint = '/login/';
  static const String verifyOtpEndpoint = '/verify-otp/';
  static const String resendOtpEndpoint = '/resend-otp/';
  static const String logoutEndpoint = '/logout/';
  static const String refreshTokenEndpoint = '/token/refresh/';
  static const String changePasswordEndpoint = '/change-password/';
  static const String profileEndpoint = '/profile/';

  // Password Reset Endpoints
  static const String passwordResetRequestEndpoint = '/password-reset/request/';
  static const String passwordResetVerifyOtpEndpoint = '/password-reset/verify-otp/';
  static const String passwordResetConfirmEndpoint = '/password-reset/confirm/';
  static const String passwordResetResendOtpEndpoint = '/password-reset/resend-otp/';


  // Storage Keys - Authentication specific
  static const String authAccessTokenKey = 'auth_access_token';
  static const String authRefreshTokenKey = 'auth_refresh_token';
  static const String authUserDataKey = 'auth_user_data';
  static const String authIsLoggedInKey = 'auth_is_logged_in';
  static const String authDeviceTokenKey = 'auth_device_token';
  static const String authBiometricEnabledKey = 'auth_biometric_enabled';
  static const String authRememberMeKey = 'auth_remember_me';

  // User States - matching Django backend
  static const int userStateInactive = 0;
  static const int userStateActive = 1;
  static const int userStateSuspended = 2;
  static const int userStatePending = 3;

  // OTP Configuration
  static const int otpCodeLength = 6;
  static const int otpExpiryMinutes = 10;
  static const int otpMaxAttempts = 3;
  static const int otpResendCooldownSeconds = 60;

  // Password Validation
  static const int authMinPasswordLength = 8;
  static const int authMaxPasswordLength = 128;
  static const int authMaxEmailLength = 254;
  static const int authMaxPhoneLength = 17;
  static const int authMaxNameLength = 255;

  // Session Management
  static const Duration authTokenRefreshInterval = Duration(minutes: 30);
  static const Duration authTokenExpiryBuffer = Duration(minutes: 5);
  static const Duration authAutoLogoutDuration = Duration(minutes: 30);
  static const Duration authSessionTimeout = Duration(hours: 24);

  // Network Timeouts - Authentication specific - INCREASED FOR HTTPS
  static const Duration authConnectTimeout = Duration(seconds: 60);
  static const Duration authReceiveTimeout = Duration(seconds: 60);
  static const Duration authSendTimeout = Duration(seconds: 60);

  // Retry Configuration
  static const int authMaxRetryAttempts = 3;
  static const Duration authRetryDelay = Duration(seconds: 2);

  // UI Constants - Authentication specific
  static const Duration authAnimationDuration = Duration(milliseconds: 300);
  static const Duration authDebounceDelay = Duration(milliseconds: 500);
  static const Duration authSnackBarDuration = Duration(seconds: 3);

  // Button Dimensions (from design mockup)
  static const double authButtonHeight = 48.0;
  static const double authButtonPaddingHorizontal = 24.0;
  static const double authButtonPaddingVertical = 10.0;
  static const double authButtonBorderRadius = 10.0;

  // Input Field Dimensions
  static const double authInputHeight = 48.0;
  static const double authInputPaddingHorizontal = 16.0;
  static const double authInputPaddingVertical = 12.0;
  static const double authInputBorderRadius = 8.0;

  // OTP Input Dimensions
  static const double otpBoxSize = 48.0;
  static const double otpBoxHeight = 56.0;
  static const double otpBoxBorderRadius = 8.0;
  static const double otpBoxSpacing = 8.0;

  // Error Messages - Authentication specific
  static const String authNetworkErrorMessage = 'Network error. Please check your connection.';
  static const String authServerErrorMessage = 'Server error. Please try again later.';
  static const String authUnauthorizedMessage = 'Session expired. Please login again.';
  static const String authValidationErrorMessage = 'Please check your input and try again.';
  static const String authUnknownErrorMessage = 'An unexpected error occurred.';
  static const String authAccountLockedMessage = 'Account locked due to multiple failed attempts.';
  static const String authOtpExpiredMessage = 'OTP code has expired. Please request a new one.';
  static const String authOtpInvalidMessage = 'Invalid OTP code. Please try again.';

  // Success Messages - Authentication specific
  static const String authRegistrationSuccessMessage = 'Registration successful! Please verify your email.';
  static const String authLoginSuccessMessage = 'Login successful!';
  static const String authOtpSentMessage = 'OTP sent successfully.';
  static const String authOtpVerifiedMessage = 'OTP verified successfully.';
  static const String authPasswordChangedMessage = 'Password changed successfully.';
  static const String authLogoutSuccessMessage = 'Logged out successfully.';
  static const String authProfileUpdatedMessage = 'Profile updated successfully.';

  // Validation Regex Patterns
  static const String authEmailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String authPhonePattern = r'^\+?1?\d{9,15}$';
  static const String authPasswordPattern = r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$';
  static const String authPasswordResetPattern = r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#$%^&*()_+\-=\[\]{}|;:,.<>?]).{8,}$';
  static const String authNamePattern = r'^[a-zA-Z\s]{2,}$';
  static const String authOtpPattern = r'^\d{6}$';

  // HTTP Status Codes
  static const int authHttpOk = 200;
  static const int authHttpCreated = 201;
  static const int authHttpBadRequest = 400;
  static const int authHttpUnauthorized = 401;
  static const int authHttpForbidden = 403;
  static const int authHttpNotFound = 404;
  static const int authHttpTooManyRequests = 429;
  static const int authHttpInternalServerError = 500;

  // Device Information
  static const String authPlatformAndroid = 'android';
  static const String authPlatformIOS = 'ios';
  static const String authAppName = 'PetroPal';
  static const String authAppVersion = '2.0.0';

  // Biometric Authentication
  static const String authBiometricReason = 'Please authenticate to access your account';
  static const String authBiometricTitle = 'Biometric Authentication';
  static const String authBiometricSubtitle = 'Use your fingerprint or face to authenticate';

  // Rate Limiting
  static const int authLoginRateLimit = 5; // 5 attempts per 5 minutes
  static const int authRegistrationRateLimit = 3; // 3 attempts per hour
  static const int authOtpRateLimit = 3; // 3 OTP requests per 10 minutes

  // Cache Configuration
  static const Duration authCacheMaxAge = Duration(hours: 24);
  static const int authCacheMaxEntries = 100;

  // Google Sign-In
  static const String googleSignInButtonText = 'Continue with Google';
  static const String googleSignUpButtonText = 'Sign up with Google';

  /// Get the full authentication endpoint URL - FIXED
  static String getAuthEndpoint(String endpoint) {
    return '$authBaseEndpoint$endpoint';
  }

  /// Get the complete API URL including base URL - FIXED
  static String getCompleteApiUrl(String endpoint) {
    return '$authBaseUrl$authBaseEndpoint$endpoint';
  }

  /// Check if the status code indicates success
  static bool isAuthSuccessStatusCode(int statusCode) {
    return statusCode >= 200 && statusCode < 300;
  }

  /// Check if the status code indicates a client error
  static bool isAuthClientError(int statusCode) {
    return statusCode >= 400 && statusCode < 500;
  }

  /// Check if the status code indicates a server error
  static bool isAuthServerError(int statusCode) {
    return statusCode >= 500 && statusCode < 600;
  }

  /// Get user state as readable string
  static String getUserStateString(int state) {
    switch (state) {
      case userStateInactive:
        return 'Inactive';
      case userStateActive:
        return 'Active';
      case userStateSuspended:
        return 'Suspended';
      case userStatePending:
        return 'Pending';
      default:
        return 'Unknown';
    }
  }
}