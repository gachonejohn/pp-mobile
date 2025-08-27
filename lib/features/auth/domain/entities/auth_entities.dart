import 'package:equatable/equatable.dart';

/// Domain entity representing authentication tokens
/// Contains access token, refresh token and expiry information
class AuthTokens extends Equatable {
  final String accessToken;
  final String refreshToken;
  final DateTime? expiresAt;

  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    this.expiresAt,
  });

  /// Check if the access token is expired
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  /// Check if the token will expire soon (within 5 minutes)
  bool get willExpireSoon {
    if (expiresAt == null) return false;
    final buffer = DateTime.now().add(const Duration(minutes: 5));
    return buffer.isAfter(expiresAt!);
  }

  /// Create a copy with updated values
  AuthTokens copyWith({
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
  }) {
    return AuthTokens(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  @override
  List<Object?> get props => [accessToken, refreshToken, expiresAt];

  @override
  String toString() {
    return 'AuthTokens(accessToken: ${accessToken.substring(0, 10)}..., refreshToken: ${refreshToken.substring(0, 10)}..., expiresAt: $expiresAt)';
  }
}

/// Domain entity representing a user
/// Contains all user information from the backend
class User extends Equatable {
  final String accId;
  final String email;
  final String? phone;
  final String? fullName;
  final bool isVerified;
  final int state;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastLogin;
  final String? deviceToken;

  const User({
    required this.accId,
    required this.email,
    this.phone,
    this.fullName,
    required this.isVerified,
    required this.state,
    required this.createdAt,
    required this.updatedAt,
    this.lastLogin,
    this.deviceToken,
  });

  /// Check if the user is active (state = 1)
  bool get isActive => state == 1;

  /// Check if the user is pending verification (state = 3)
  bool get isPending => state == 3;

  /// Check if the user is suspended (state = 2)
  bool get isSuspended => state == 2;

  /// Check if the user is inactive (state = 0)
  bool get isInactive => state == 0;

  /// Get user state as readable string
  String get stateString {
    switch (state) {
      case 0:
        return 'Inactive';
      case 1:
        return 'Active';
      case 2:
        return 'Suspended';
      case 3:
        return 'Pending';
      default:
        return 'Unknown';
    }
  }

  /// Get display name (full name or email)
  String get displayName => fullName?.isNotEmpty == true ? fullName! : email;

  /// Get initials for avatar
  String get initials {
    if (fullName?.isNotEmpty == true) {
      final parts = fullName!.split(' ');
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return fullName![0].toUpperCase();
    }
    return email[0].toUpperCase();
  }

  /// Create a copy with updated values
  User copyWith({
    String? accId,
    String? email,
    String? phone,
    String? fullName,
    bool? isVerified,
    int? state,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLogin,
    String? deviceToken,
  }) {
    return User(
      accId: accId ?? this.accId,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      fullName: fullName ?? this.fullName,
      isVerified: isVerified ?? this.isVerified,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLogin: lastLogin ?? this.lastLogin,
      deviceToken: deviceToken ?? this.deviceToken,
    );
  }

  @override
  List<Object?> get props => [
        accId,
        email,
        phone,
        fullName,
        isVerified,
        state,
        createdAt,
        updatedAt,
        lastLogin,
        deviceToken,
      ];

  @override
  String toString() {
    return 'User(accId: $accId, email: $email, fullName: $fullName, isVerified: $isVerified, state: $state)';
  }
}

/// Domain entity representing the authentication status
/// Used to track the current state of user authentication
class AuthStatus extends Equatable {
  final bool isAuthenticated;
  final User? user;
  final AuthTokens? tokens;
  final String? error;

  const AuthStatus({
    required this.isAuthenticated,
    this.user,
    this.tokens,
    this.error,
  });

  /// Create an authenticated status
  const AuthStatus.authenticated({
    required User user,
    required AuthTokens tokens,
  }) : this(
          isAuthenticated: true,
          user: user,
          tokens: tokens,
          error: null,
        );

  /// Create an unauthenticated status
  const AuthStatus.unauthenticated({String? error})
      : this(
          isAuthenticated: false,
          user: null,
          tokens: null,
          error: error,
        );

  /// Create an initial/loading status
  const AuthStatus.initial()
      : this(
          isAuthenticated: false,
          user: null,
          tokens: null,
          error: null,
        );

  /// Check if tokens need refresh
  bool get needsTokenRefresh {
    if (!isAuthenticated || tokens == null) return false;
    return tokens!.willExpireSoon;
  }

  /// Create a copy with updated values
  AuthStatus copyWith({
    bool? isAuthenticated,
    User? user,
    AuthTokens? tokens,
    String? error,
  }) {
    return AuthStatus(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      tokens: tokens ?? this.tokens,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [isAuthenticated, user, tokens, error];

  @override
  String toString() {
    return 'AuthStatus(isAuthenticated: $isAuthenticated, user: ${user?.email}, hasTokens: ${tokens != null}, error: $error)';
  }
}

/// Domain entity for OTP verification requirements
/// Used during registration and login flows
class OtpVerification extends Equatable {
  final String accId;
  final String purpose; // 'login', 'registration', 'password_reset'
  final bool isRequired;
  final String? message;
  final int? expiryMinutes;

  const OtpVerification({
    required this.accId,
    required this.purpose,
    required this.isRequired,
    this.message,
    this.expiryMinutes,
  });

  /// Create OTP requirement for registration
  const OtpVerification.registration({
    required String accId,
    String? message,
  }) : this(
          accId: accId,
          purpose: 'registration',
          isRequired: true,
          message: message,
          expiryMinutes: 10,
        );

  /// Create OTP requirement for login
  const OtpVerification.login({
    required String accId,
    String? message,
  }) : this(
          accId: accId,
          purpose: 'login',
          isRequired: true,
          message: message,
          expiryMinutes: 10,
        );

  /// Create OTP requirement for password reset
  const OtpVerification.passwordReset({
    required String accId,
    String? message,
  }) : this(
          accId: accId,
          purpose: 'password_reset',
          isRequired: true,
          message: message,
          expiryMinutes: 10,
        );

  @override
  List<Object?> get props => [accId, purpose, isRequired, message, expiryMinutes];

  get otpExpiryMinutes => null;

  @override
  String toString() {
    return 'OtpVerification(accId: $accId, purpose: $purpose, isRequired: $isRequired)';
  }
}

/// Domain entity for device information
/// Used for tracking user sessions and security
class DeviceInfo extends Equatable {
  final String? deviceToken;
  final String? platform;
  final String? appVersion;
  final String? deviceModel;
  final String? osVersion;

  const DeviceInfo({
    this.deviceToken,
    this.platform,
    this.appVersion,
    this.deviceModel,
    this.osVersion,
  });

  /// Convert to map for API requests
  Map<String, dynamic> toMap() {
    return {
      if (deviceToken != null) 'device_token': deviceToken,
      if (platform != null) 'platform': platform,
      if (appVersion != null) 'app_version': appVersion,
      if (deviceModel != null) 'device_model': deviceModel,
      if (osVersion != null) 'os_version': osVersion,
    };
  }

  @override
  List<Object?> get props => [deviceToken, platform, appVersion, deviceModel, osVersion];

  @override
  String toString() {
    return 'DeviceInfo(platform: $platform, appVersion: $appVersion, deviceModel: $deviceModel)';
  }
}