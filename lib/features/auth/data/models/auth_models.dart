import 'package:petropal/features/auth/domain/entities/auth_entities.dart';

/// Data model for authentication tokens from API
/// Maps the Django JWT response format
class AuthTokensModel extends AuthTokens {
  const AuthTokensModel({
    required String accessToken,
    required String refreshToken,
    DateTime? expiresAt,
  }) : super(
          accessToken: accessToken,
          refreshToken: refreshToken,
          expiresAt: expiresAt,
        );

  /// Create from API JSON response - handles Django JWT format
  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    return AuthTokensModel(
      accessToken: json['access'] as String,
      refreshToken: json['refresh'] as String,
      expiresAt: json['expires_at'] != null 
          ? DateTime.parse(json['expires_at'] as String)
          : _calculateExpiryFromJWT(json['access'] as String),
    );
  }

  /// Create from storage JSON format
  factory AuthTokensModel.fromStorageJson(Map<String, dynamic> json) {
    return AuthTokensModel(
      accessToken: json['access_token'] as String? ?? json['access'] as String,
      refreshToken: json['refresh_token'] as String? ?? json['refresh'] as String,
      expiresAt: json['expires_at'] != null 
          ? DateTime.parse(json['expires_at'] as String)
          : null,
    );
  }

  /// Convert to JSON for API requests
  Map<String, dynamic> toApiJson() {
    return {
      'access': accessToken,
      'refresh': refreshToken,
      if (expiresAt != null) 'expires_at': expiresAt!.toIso8601String(),
    };
  }

  /// Convert to JSON for local storage
  Map<String, dynamic> toStorageJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      if (expiresAt != null) 'expires_at': expiresAt!.toIso8601String(),
    };
  }

  /// Backward compatibility - defaults to storage format
  Map<String, dynamic> toJson() => toStorageJson();

  /// Convert to domain entity
  AuthTokens toEntity() {
    return AuthTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
    );
  }

  /// Create from domain entity
  factory AuthTokensModel.fromEntity(AuthTokens entity) {
    return AuthTokensModel(
      accessToken: entity.accessToken,
      refreshToken: entity.refreshToken,
      expiresAt: entity.expiresAt,
    );
  }

  /// Helper method to calculate JWT expiry (basic implementation)
  static DateTime? _calculateExpiryFromJWT(String jwt) {
    try {
      // Basic JWT parsing - in production, use a proper JWT library
      final parts = jwt.split('.');
      if (parts.length != 3) return null;
      
      // For now, return a default expiry of 15 minutes
      return DateTime.now().add(const Duration(minutes: 15));
    } catch (e) {
      return null;
    }
  }

  @override
  String toString() {
    return 'AuthTokensModel(accessToken: ${accessToken.substring(0, 20)}..., refreshToken: ${refreshToken.substring(0, 20)}..., expiresAt: $expiresAt)';
  }
}

/// Data model for user from API
/// Maps the Django User model response
class UserModel extends User {
  const UserModel({
    required String accId,
    required String email,
    String? phone,
    String? fullName,
    required bool isVerified,
    required int state,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? lastLogin,
    String? deviceToken,
  }) : super(
          accId: accId,
          email: email,
          phone: phone,
          fullName: fullName,
          isVerified: isVerified,
          state: state,
          createdAt: createdAt,
          updatedAt: updatedAt,
          lastLogin: lastLogin,
          deviceToken: deviceToken,
        );

  /// Create from API JSON response
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      accId: json['acc_id'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      fullName: json['full_name'] as String?,
      isVerified: json['is_verified'] as bool,
      state: json['state'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      lastLogin: json['last_login'] != null 
          ? DateTime.parse(json['last_login'] as String)
          : null,
      deviceToken: json['device_token'] as String?,
    );
  }

  /// Convert to JSON for API requests
  Map<String, dynamic> toApiJson() {
    return {
      'acc_id': accId,
      'email': email,
      if (phone != null) 'phone': phone,
      if (fullName != null) 'full_name': fullName,
      'is_verified': isVerified,
      'state': state,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (lastLogin != null) 'last_login': lastLogin!.toIso8601String(),
      if (deviceToken != null) 'device_token': deviceToken,
    };
  }

  /// Convert to JSON for local storage
  Map<String, dynamic> toStorageJson() {
    return toApiJson(); // Same format for storage
  }

  /// Backward compatibility - defaults to storage format
  Map<String, dynamic> toJson() => toStorageJson();

  /// Convert to domain entity
  User toEntity() {
    return User(
      accId: accId,
      email: email,
      phone: phone,
      fullName: fullName,
      isVerified: isVerified,
      state: state,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastLogin: lastLogin,
      deviceToken: deviceToken,
    );
  }

  /// Create from domain entity
  factory UserModel.fromEntity(User entity) {
    return UserModel(
      accId: entity.accId,
      email: entity.email,
      phone: entity.phone,
      fullName: entity.fullName,
      isVerified: entity.isVerified,
      state: entity.state,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      lastLogin: entity.lastLogin,
      deviceToken: entity.deviceToken,
    );
  }

  /// Create a copy with updated values
  UserModel copyWith({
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
    return UserModel(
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
  String toString() {
    return 'UserModel(accId: $accId, email: $email, fullName: $fullName, isVerified: $isVerified, state: $state)';
  }
}

/// Data model for OTP verification response
/// Handles different OTP scenarios from the API (registration, login, password reset)
class OtpVerificationModel extends OtpVerification {
  const OtpVerificationModel({
    required String accId,
    required String purpose,
    required bool isRequired,
    String? message,
    int? expiryMinutes,
  }) : super(
          accId: accId,
          purpose: purpose,
          isRequired: isRequired,
          message: message,
          expiryMinutes: expiryMinutes,
        );

  /// Create from registration API response
  factory OtpVerificationModel.fromRegistrationResponse(Map<String, dynamic> json) {
    return OtpVerificationModel(
      accId: json['acc_id'] as String,
      purpose: 'registration',
      isRequired: json['requires_verification'] as bool? ?? true,
      message: json['message'] as String?,
      expiryMinutes: 10, // Default OTP expiry
    );
  }

  /// Create from login API response (handles requires_otp field)
  factory OtpVerificationModel.fromLoginResponse(Map<String, dynamic> json) {
    return OtpVerificationModel(
      accId: json['acc_id'] as String,
      purpose: 'login',
      // Handle both 'requires_otp' and 'requires_verification' fields
      isRequired: json['requires_otp'] as bool? ?? 
                  json['requires_verification'] as bool? ?? 
                  true,
      message: json['message'] as String?,
      expiryMinutes: 10,
    );
  }

  /// Create from password reset API response
  factory OtpVerificationModel.fromPasswordResetResponse(Map<String, dynamic> json) {
    return OtpVerificationModel(
      accId: json['acc_id'] as String,
      purpose: 'password_reset',
      isRequired: true,
      message: json['message'] as String?,
      expiryMinutes: 10,
    );
  }

  /// Create from generic API response with flexible field handling
  factory OtpVerificationModel.fromApiResponse(
    Map<String, dynamic> json, 
    String purpose,
  ) {
    return OtpVerificationModel(
      accId: json['acc_id'] as String,
      purpose: purpose,
      // Handle multiple possible field names for OTP requirement
      isRequired: json['requires_verification'] as bool? ?? 
                  json['requires_otp'] as bool? ?? 
                  json['otp_required'] as bool? ?? 
                  true,
      message: json['message'] as String?,
      expiryMinutes: json['expiry_minutes'] as int? ?? 10,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'acc_id': accId,
      'purpose': purpose,
      'is_required': isRequired,
      if (message != null) 'message': message,
      if (expiryMinutes != null) 'expiry_minutes': expiryMinutes,
    };
  }

  /// Convert to domain entity
  OtpVerification toEntity() {
    return OtpVerification(
      accId: accId,
      purpose: purpose,
      isRequired: isRequired,
      message: message,
      expiryMinutes: expiryMinutes,
    );
  }

  /// Create from domain entity
  factory OtpVerificationModel.fromEntity(OtpVerification entity) {
    return OtpVerificationModel(
      accId: entity.accId,
      purpose: entity.purpose,
      isRequired: entity.isRequired,
      message: entity.message,
      expiryMinutes: entity.expiryMinutes,
    );
  }

  @override
  String toString() {
    return 'OtpVerificationModel(accId: $accId, purpose: $purpose, isRequired: $isRequired, message: $message)';
  }
}

/// Data model for authentication status
/// Manages the complete authentication state
class AuthStatusModel extends AuthStatus {
  const AuthStatusModel({
    required bool isAuthenticated,
    User? user,
    AuthTokens? tokens,
    String? error,
  }) : super(
          isAuthenticated: isAuthenticated,
          user: user,
          tokens: tokens,
          error: error,
        );

  /// Create authenticated status from OTP verification response
  factory AuthStatusModel.fromOtpVerificationResponse(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>;
    final tokensJson = json['tokens'] as Map<String, dynamic>;
    
    final user = UserModel.fromJson(userJson);
    final tokens = AuthTokensModel.fromJson(tokensJson);
    
    return AuthStatusModel(
      isAuthenticated: true,
      user: user.toEntity(),
      tokens: tokens.toEntity(),
      error: null,
    );
  }

  /// Create from login response (if direct login without OTP)
  factory AuthStatusModel.fromLoginResponse(Map<String, dynamic> json) {
    if (json.containsKey('user') && json.containsKey('tokens')) {
      return AuthStatusModel.fromOtpVerificationResponse(json);
    } else {
      // Login requires OTP
      return AuthStatusModel.unauthenticated(
        error: json['message'] as String? ?? 'OTP verification required',
      );
    }
  }

  /// Create from stored data
  factory AuthStatusModel.fromStoredData({
    required User user,
    required AuthTokens tokens,
  }) {
    return AuthStatusModel(
      isAuthenticated: true,
      user: user,
      tokens: tokens,
      error: null,
    );
  }

  /// Create unauthenticated status
  factory AuthStatusModel.unauthenticated({String? error}) {
    return AuthStatusModel(
      isAuthenticated: false,
      user: null,
      tokens: null,
      error: error,
    );
  }

  /// Create initial/loading status
  factory AuthStatusModel.initial() {
    return const AuthStatusModel(
      isAuthenticated: false,
      user: null,
      tokens: null,
      error: null,
    );
  }

  /// Convert to domain entity
  AuthStatus toEntity() {
    return AuthStatus(
      isAuthenticated: isAuthenticated,
      user: user,
      tokens: tokens,
      error: error,
    );
  }

  /// Create from domain entity
  factory AuthStatusModel.fromEntity(AuthStatus entity) {
    return AuthStatusModel(
      isAuthenticated: entity.isAuthenticated,
      user: entity.user,
      tokens: entity.tokens,
      error: entity.error,
    );
  }

  /// Convert to JSON for storage
  Map<String, dynamic> toStorageJson() {
    return {
      'is_authenticated': isAuthenticated,
      if (user != null) 'user': UserModel.fromEntity(user!).toStorageJson(),
      if (tokens != null) 'tokens': AuthTokensModel.fromEntity(tokens!).toStorageJson(),
      if (error != null) 'error': error,
    };
  }

  /// Backward compatibility - defaults to storage format
  Map<String, dynamic> toJson() => toStorageJson();

  /// Create from storage JSON
  factory AuthStatusModel.fromStorageJson(Map<String, dynamic> json) {
    return AuthStatusModel(
      isAuthenticated: json['is_authenticated'] as bool,
      user: json['user'] != null 
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>).toEntity()
          : null,
      tokens: json['tokens'] != null 
          ? AuthTokensModel.fromStorageJson(json['tokens'] as Map<String, dynamic>).toEntity()
          : null,
      error: json['error'] as String?,
    );
  }

  /// Create from JSON (backward compatibility)
  factory AuthStatusModel.fromJson(Map<String, dynamic> json) {
    return AuthStatusModel.fromStorageJson(json);
  }

  /// Create a copy with updated values
  AuthStatusModel copyWith({
    bool? isAuthenticated,
    User? user,
    AuthTokens? tokens,
    String? error,
  }) {
    return AuthStatusModel(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      tokens: tokens ?? this.tokens,
      error: error ?? this.error,
    );
  }

  @override
  String toString() {
    return 'AuthStatusModel(isAuthenticated: $isAuthenticated, user: ${user?.email}, hasTokens: ${tokens != null}, error: $error)';
  }
}