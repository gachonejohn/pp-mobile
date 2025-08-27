

// ===========================
// LOCAL DATA SOURCE
// ===========================

import 'package:petropal/core/constants/auth_constants.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/core/services/local_storage_service.dart';
import 'package:petropal/core/services/token_service.dart';
import 'package:petropal/features/auth/data/models/auth_models.dart';
import 'package:petropal/features/auth/domain/entities/auth_entities.dart';

/// Authentication local data source interface
/// Handles local storage operations for authentication data
abstract class AuthLocalDataSource {
  /// Save authentication data
  Future<void> saveAuthData({
    required User user,
    required AuthTokens tokens,
  });

  /// Get cached authentication data
  Future<AuthStatus?> getCachedAuthData();

  /// Clear authentication data
  Future<void> clearAuthData();

  /// Save user data
  Future<void> saveUserData(User user);

  /// Get cached user data
  Future<User?> getCachedUserData();

  /// Save tokens
  Future<void> saveTokens(AuthTokens tokens);

  /// Get cached tokens
  Future<AuthTokens?> getCachedTokens();

  /// Check if user is logged in
  Future<bool> isLoggedIn();

  /// Set login status
  Future<void> setLoginStatus(bool isLoggedIn);
}

/// Implementation of AuthLocalDataSource
/// Uses local storage service to persist authentication data
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final LocalStorageService localStorageService;
  final TokenService tokenService;

  AuthLocalDataSourceImpl({
    required this.localStorageService,
    required this.tokenService,
  });

  @override
  Future<void> saveAuthData({
    required User user,
    required AuthTokens tokens,
  }) async {
    try {
      // Save user data
      await saveUserData(user);
      
      // Save tokens
      await saveTokens(tokens);
      
      // Set login status
      await setLoginStatus(true);
    } catch (e) {
      throw CacheException(message: 'Failed to save auth data: $e');
    }
  }

  @override
  Future<AuthStatus?> getCachedAuthData() async {
    try {
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) return null;

      final user = await getCachedUserData();
      final tokens = await getCachedTokens();

      if (user != null && tokens != null) {
        return AuthStatus.authenticated(user: user, tokens: tokens);
      }

      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get cached auth data: $e');
    }
  }

  @override
Future<void> clearAuthData() async {
  print("\n===== CLEARING AUTH DATA START =====");
  try {
    // Clear tokens
    print("[AuthLocalDataSource] Clearing tokens via TokenService");
    await tokenService.clearTokens();
    print("[AuthLocalDataSource] Tokens cleared successfully");
    
    // Clear user data
    print("[AuthLocalDataSource] Removing user data from secure storage");
    await localStorageService.removeSecure(AuthConstants.authUserDataKey);
    print("[AuthLocalDataSource] User data removed successfully");
    
    // Set login status to false
    print("[AuthLocalDataSource] Setting login status to false");
    await setLoginStatus(false);
    print("[AuthLocalDataSource] Login status updated successfully");
    
    // Clear any remember me settings if applicable
    print("[AuthLocalDataSource] Clearing additional auth settings");
    await localStorageService.remove(AuthConstants.authRememberMeKey);
    
    print("[AuthLocalDataSource] ✅ All auth data cleared successfully");
    print("===== CLEARING AUTH DATA END =====\n");
  } catch (e) {
    print("[AuthLocalDataSource] ❌ Error clearing auth data: $e");
    print("===== CLEARING AUTH DATA FAILED =====\n");
    throw CacheException(message: 'Failed to clear auth data: $e');
  }
}

  @override
  Future<void> saveUserData(User user) async {
    try {
      final userModel = UserModel.fromEntity(user);
      await localStorageService.setSecureJson(
        AuthConstants.authUserDataKey,
        userModel.toJson(),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to save user data: $e');
    }
  }

  @override
  Future<User?> getCachedUserData() async {
    try {
      final userData = await localStorageService.getSecureJson(
        AuthConstants.authUserDataKey,
      );

      if (userData != null) {
        final userModel = UserModel.fromJson(userData);
        return userModel.toEntity();
      }

      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get cached user data: $e');
    }
  }

  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    try {
      await tokenService.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
    } catch (e) {
      throw CacheException(message: 'Failed to save tokens: $e');
    }
  }

  @override
  Future<AuthTokens?> getCachedTokens() async {
    try {
      final accessToken = await tokenService.getAccessToken();
      final refreshToken = await tokenService.getRefreshToken();

      if (accessToken != null && refreshToken != null) {
        // Get expiry date from token
        final expiryDate = await tokenService.getTokenExpiryDate();
        
        return AuthTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
          expiresAt: expiryDate,
        );
      }

      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get cached tokens: $e');
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      return await localStorageService.getBool(
        AuthConstants.authIsLoggedInKey,
      ) ?? false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> setLoginStatus(bool isLoggedIn) async {
    try {
      await localStorageService.setBool(
        AuthConstants.authIsLoggedInKey,
        isLoggedIn,
      );
    } catch (e) {
      throw CacheException(message: 'Failed to set login status: $e');
    }
  }
}