import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../constants/auth_constants.dart';
import 'local_storage_service.dart';

/// Token service interface
/// Handles JWT token operations and management
abstract class TokenService {
  /// Get the current access token
  Future<String?> getAccessToken();
  
  /// Get the current refresh token
  Future<String?> getRefreshToken();
  
  /// Save both access and refresh tokens
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });
  
  /// Clear all stored tokens
  Future<void> clearTokens();
  
  /// Check if access token exists
  Future<bool> hasAccessToken();
  
  /// Check if refresh token exists
  Future<bool> hasRefreshToken();
  
  /// Check if access token is expired
  Future<bool> isAccessTokenExpired();
  
  /// Check if access token will expire soon
  Future<bool> willAccessTokenExpireSoon();
  
  /// Get token expiry date
  Future<DateTime?> getTokenExpiryDate();
  
  /// Decode JWT token payload
  Map<String, dynamic>? decodeToken(String token);
  
  /// Check if token is valid (not expired and properly formatted)
  bool isTokenValid(String token);
}

/// Implementation of TokenService
/// Provides JWT token management functionality
class TokenServiceImpl implements TokenService {
  final LocalStorageService localStorageService;

  TokenServiceImpl({required this.localStorageService});

  @override
  Future<String?> getAccessToken() async {
    return await localStorageService.getSecureString(
      AuthConstants.authAccessTokenKey,
    );
  }

  @override
  Future<String?> getRefreshToken() async {
    return await localStorageService.getSecureString(
      AuthConstants.authRefreshTokenKey,
    );
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await localStorageService.setSecureString(
      AuthConstants.authAccessTokenKey,
      accessToken,
    );
    await localStorageService.setSecureString(
      AuthConstants.authRefreshTokenKey,
      refreshToken,
    );
    
    // Set login status to true when tokens are saved
    await localStorageService.setBool(
      AuthConstants.authIsLoggedInKey,
      true,
    );
    
    if (kDebugMode) {
    }
  }

 @override
Future<void> clearTokens() async {
  try {
    await localStorageService.removeSecure(AuthConstants.authAccessTokenKey);
    
    await localStorageService.removeSecure(AuthConstants.authRefreshTokenKey);
    
    // Set login status to false
    await localStorageService.setBool(AuthConstants.authIsLoggedInKey, false);
    
  } catch (e) {
    // Fix: Use the proper exception construction syntax
    throw Exception('Failed to clear tokens: $e');
    // Or if you want to use CacheException, make sure to import it and use:
    // throw CacheException(message: 'Failed to clear tokens: $e');
  }
}

  @override
  Future<bool> hasAccessToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<bool> hasRefreshToken() async {
    final token = await getRefreshToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<bool> isAccessTokenExpired() async {
    final token = await getAccessToken();
    if (token == null) return true;
    
    return !isTokenValid(token);
  }

  @override
  Future<bool> willAccessTokenExpireSoon() async {
    final expiryDate = await getTokenExpiryDate();
    if (expiryDate == null) return true;
    
    final now = DateTime.now();
    final timeUntilExpiry = expiryDate.difference(now);
    
    // Check if token will expire within the buffer time
    return timeUntilExpiry <= AuthConstants.authTokenExpiryBuffer;
  }

  @override
  Future<DateTime?> getTokenExpiryDate() async {
    final token = await getAccessToken();
    if (token == null) return null;
    
    final payload = decodeToken(token);
    if (payload == null) return null;
    
    final exp = payload['exp'];
    if (exp == null) return null;
    
    try {
      // JWT exp is in seconds since epoch
      return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    } catch (e) {
      if (kDebugMode) {
      }
      return null;
    }
  }

  @override
  Map<String, dynamic>? decodeToken(String token) {
    try {
      // JWT format: header.payload.signature
      final parts = token.split('.');
      if (parts.length != 3) {
        if (kDebugMode) {
        }
        return null;
      }

      // Decode the payload (second part)
      final payload = parts[1];
      
      // Add padding if necessary for base64 decoding
      final normalizedPayload = _normalizeBase64(payload);
      
      // Decode base64
      final decoded = base64Url.decode(normalizedPayload);
      final jsonString = utf8.decode(decoded);
      
      // Parse JSON
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      if (kDebugMode) {
      }
      return null;
    }
  }

  @override
  bool isTokenValid(String token) {
    if (token.isEmpty) return false;
    
    final payload = decodeToken(token);
    if (payload == null) return false;
    
    // Check if token has expiry
    final exp = payload['exp'];
    if (exp == null) return false;
    
    try {
      // JWT exp is in seconds since epoch
      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      final now = DateTime.now();
      
      // Token is valid if it hasn't expired
      return now.isBefore(expiryDate);
    } catch (e) {
      if (kDebugMode) {
      }
      return false;
    }
  }

  /// Normalize base64 string for decoding
  /// Adds padding if necessary
  String _normalizeBase64(String str) {
    switch (str.length % 4) {
      case 0:
        return str;
      case 2:
        return '${str}==';
      case 3:
        return '${str}=';
      default:
        throw Exception('Invalid base64 string');
    }
  }

  /// Get user ID from access token
  Future<String?> getUserIdFromToken() async {
    final token = await getAccessToken();
    if (token == null) return null;
    
    final payload = decodeToken(token);
    if (payload == null) return null;
    
    // Common JWT claims for user ID
    return payload['user_id']?.toString() ?? 
           payload['sub']?.toString() ?? 
           payload['id']?.toString();
  }

  /// Get user email from access token
  Future<String?> getUserEmailFromToken() async {
    final token = await getAccessToken();
    if (token == null) return null;
    
    final payload = decodeToken(token);
    if (payload == null) return null;
    
    return payload['email']?.toString();
  }

  /// Check if user has specific permission from token
  Future<bool> hasPermission(String permission) async {
    final token = await getAccessToken();
    if (token == null) return false;
    
    final payload = decodeToken(token);
    if (payload == null) return false;
    
    final permissions = payload['permissions'] as List<dynamic>?;
    if (permissions == null) return false;
    
    return permissions.contains(permission);
  }

  /// Get token issued at date
  Future<DateTime?> getTokenIssuedAt() async {
    final token = await getAccessToken();
    if (token == null) return null;
    
    final payload = decodeToken(token);
    if (payload == null) return null;
    
    final iat = payload['iat'];
    if (iat == null) return null;
    
    try {
      // JWT iat is in seconds since epoch
      return DateTime.fromMillisecondsSinceEpoch(iat * 1000);
    } catch (e) {
      if (kDebugMode) {
      }
      return null;
    }
  }

  /// Get time until token expires
  Future<Duration?> getTimeUntilExpiry() async {
    final expiryDate = await getTokenExpiryDate();
    if (expiryDate == null) return null;
    
    final now = DateTime.now();
    final timeUntilExpiry = expiryDate.difference(now);
    
    // Return null if already expired
    return timeUntilExpiry.isNegative ? null : timeUntilExpiry;
  }

  /// Format token for Authorization header
  String formatTokenForHeader(String token) {
    return 'Bearer $token';
  }

  /// Validate token format (basic JWT structure check)
  bool hasValidJwtFormat(String token) {
    final parts = token.split('.');
    return parts.length == 3 && 
           parts.every((part) => part.isNotEmpty);
  }
}