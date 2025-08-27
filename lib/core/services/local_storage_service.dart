import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/auth_constants.dart';

/// Local storage service interface
/// Provides methods for storing and retrieving data locally
abstract class LocalStorageService {
  // String operations
  Future<void> setString(String key, String value);
  Future<String?> getString(String key);
  
  // Secure string operations (for sensitive data like tokens)
  Future<void> setSecureString(String key, String value);
  Future<String?> getSecureString(String key);
  
  // Boolean operations
  Future<void> setBool(String key, bool value);
  Future<bool?> getBool(String key);
  
  // Integer operations
  Future<void> setInt(String key, int value);
  Future<int?> getInt(String key);
  
  // Double operations
  Future<void> setDouble(String key, double value);
  Future<double?> getDouble(String key);
  
  // List operations
  Future<void> setStringList(String key, List<String> value);
  Future<List<String>?> getStringList(String key);
  
  // JSON operations
  Future<void> setJson(String key, Map<String, dynamic> value);
  Future<Map<String, dynamic>?> getJson(String key);
  
  // Secure JSON operations
  Future<void> setSecureJson(String key, Map<String, dynamic> value);
  Future<Map<String, dynamic>?> getSecureJson(String key);
  
  // Remove operations
  Future<void> remove(String key);
  Future<void> removeSecure(String key);
  Future<void> clear();
  Future<void> clearSecure();
  
  // Check operations
  Future<bool> containsKey(String key);
  Future<bool> containsSecureKey(String key);
}

/// Implementation of LocalStorageService
/// Uses SharedPreferences for regular data and FlutterSecureStorage for sensitive data
class LocalStorageServiceImpl implements LocalStorageService {
  final SharedPreferences sharedPreferences;
  final FlutterSecureStorage secureStorage;

  LocalStorageServiceImpl({
    required this.sharedPreferences,
    required this.secureStorage,
  });

  // ===========================
  // String Operations
  // ===========================

  @override
  Future<void> setString(String key, String value) async {
    await sharedPreferences.setString(key, value);
  }

  @override
  Future<String?> getString(String key) async {
    return sharedPreferences.getString(key);
  }

  @override
  Future<void> setSecureString(String key, String value) async {
    await secureStorage.write(key: key, value: value);
  }

  @override
  Future<String?> getSecureString(String key) async {
    return await secureStorage.read(key: key);
  }

  // ===========================
  // Boolean Operations
  // ===========================

  @override
  Future<void> setBool(String key, bool value) async {
    await sharedPreferences.setBool(key, value);
  }

  @override
  Future<bool?> getBool(String key) async {
    return sharedPreferences.getBool(key);
  }

  // ===========================
  // Integer Operations
  // ===========================

  @override
  Future<void> setInt(String key, int value) async {
    await sharedPreferences.setInt(key, value);
  }

  @override
  Future<int?> getInt(String key) async {
    return sharedPreferences.getInt(key);
  }

  // ===========================
  // Double Operations
  // ===========================

  @override
  Future<void> setDouble(String key, double value) async {
    await sharedPreferences.setDouble(key, value);
  }

  @override
  Future<double?> getDouble(String key) async {
    return sharedPreferences.getDouble(key);
  }

  // ===========================
  // List Operations
  // ===========================

  @override
  Future<void> setStringList(String key, List<String> value) async {
    await sharedPreferences.setStringList(key, value);
  }

  @override
  Future<List<String>?> getStringList(String key) async {
    return sharedPreferences.getStringList(key);
  }

  // ===========================
  // JSON Operations
  // ===========================

  @override
  Future<void> setJson(String key, Map<String, dynamic> value) async {
    final jsonString = jsonEncode(value);
    await sharedPreferences.setString(key, jsonString);
  }

  @override
  Future<Map<String, dynamic>?> getJson(String key) async {
    final jsonString = sharedPreferences.getString(key);
    if (jsonString == null) return null;
    
    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> setSecureJson(String key, Map<String, dynamic> value) async {
    final jsonString = jsonEncode(value);
    await secureStorage.write(key: key, value: jsonString);
  }

  @override
  Future<Map<String, dynamic>?> getSecureJson(String key) async {
    final jsonString = await secureStorage.read(key: key);
    if (jsonString == null) return null;
    
    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  // ===========================
  // Remove Operations
  // ===========================

  @override
  Future<void> remove(String key) async {
    await sharedPreferences.remove(key);
  }

  @override
  Future<void> removeSecure(String key) async {
    await secureStorage.delete(key: key);
  }

  @override
  Future<void> clear() async {
    await sharedPreferences.clear();
  }

  @override
  Future<void> clearSecure() async {
    await secureStorage.deleteAll();
  }

  // ===========================
  // Check Operations
  // ===========================

  @override
  Future<bool> containsKey(String key) async {
    return sharedPreferences.containsKey(key);
  }

  @override
  Future<bool> containsSecureKey(String key) async {
    final value = await secureStorage.read(key: key);
    return value != null;
  }

  // ===========================
  // Authentication Specific Helpers
  // ===========================

  /// Store authentication tokens securely
  Future<void> storeAuthTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await setSecureString(AuthConstants.authAccessTokenKey, accessToken);
    await setSecureString(AuthConstants.authRefreshTokenKey, refreshToken);
  }

  /// Get stored authentication tokens
  Future<Map<String, String?>> getAuthTokens() async {
    final accessToken = await getSecureString(AuthConstants.authAccessTokenKey);
    final refreshToken = await getSecureString(AuthConstants.authRefreshTokenKey);
    
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
    };
  }

  /// Clear authentication tokens
  Future<void> clearAuthTokens() async {
    await removeSecure(AuthConstants.authAccessTokenKey);
    await removeSecure(AuthConstants.authRefreshTokenKey);
  }

  /// Store user data
  Future<void> storeUserData(Map<String, dynamic> userData) async {
    await setSecureJson(AuthConstants.authUserDataKey, userData);
  }

  /// Get stored user data
  Future<Map<String, dynamic>?> getUserData() async {
    return await getSecureJson(AuthConstants.authUserDataKey);
  }

  /// Clear user data
  Future<void> clearUserData() async {
    await removeSecure(AuthConstants.authUserDataKey);
  }

  /// Set login status
  Future<void> setLoginStatus(bool isLoggedIn) async {
    await setBool(AuthConstants.authIsLoggedInKey, isLoggedIn);
  }

  /// Get login status
  Future<bool> getLoginStatus() async {
    return await getBool(AuthConstants.authIsLoggedInKey) ?? false;
  }

  /// Clear all authentication data
  Future<void> clearAllAuthData() async {
    await clearAuthTokens();
    await clearUserData();
    await remove(AuthConstants.authIsLoggedInKey);
    await remove(AuthConstants.authRememberMeKey);
  }
}