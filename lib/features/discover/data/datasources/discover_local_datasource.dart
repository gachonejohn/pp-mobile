// lib/features/discover/data/datasources/discover_local_datasource.dart
import 'dart:convert';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/error/exceptions.dart';
import '../../../profile/data/models/account_model.dart';

abstract class DiscoverLocalDataSource {
  Future<void> cacheSearchResults(String query, List<AccountModel> users);
  Future<List<AccountModel>?> getCachedSearchResults(String query);
  Future<void> cacheFeaturedUsers(List<AccountModel> users);
  Future<List<AccountModel>?> getCachedFeaturedUsers();
  Future<void> cacheRecommendedUsers(List<AccountModel> users);
  Future<List<AccountModel>?> getCachedRecommendedUsers();
  Future<void> clearCache();
}

class DiscoverLocalDataSourceImpl implements DiscoverLocalDataSource {
  final LocalStorageService localStorageService;
  
  static const String _searchResultsPrefix = 'search_results_';
  static const String _featuredUsersKey = 'featured_users';
  static const String _recommendedUsersKey = 'recommended_users';
  static const String _cacheTimestampSuffix = '_timestamp';
  
  // Cache duration: 1 hour for search results, 6 hours for featured/recommended
  static const Duration _searchCacheDuration = Duration(hours: 1);
  static const Duration _usersCacheDuration = Duration(hours: 6);

  DiscoverLocalDataSourceImpl({required this.localStorageService});

  @override
  Future<void> cacheSearchResults(String query, List<AccountModel> users) async {
    try {
      final cacheKey = '$_searchResultsPrefix${query.toLowerCase()}';
      final timestampKey = '$cacheKey$_cacheTimestampSuffix';
      
      final usersJson = users.map((user) => user.toJson()).toList();
      
      await localStorageService.setJson(cacheKey, {
        'users': usersJson,
        'query': query,
      });
      
      await localStorageService.setString(
        timestampKey, 
        DateTime.now().millisecondsSinceEpoch.toString(),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to cache search results: $e');
    }
  }

  @override
  Future<List<AccountModel>?> getCachedSearchResults(String query) async {
    try {
      final cacheKey = '$_searchResultsPrefix${query.toLowerCase()}';
      final timestampKey = '$cacheKey$_cacheTimestampSuffix';
      
      // Check if cache is still valid
      final timestampStr = await localStorageService.getString(timestampKey);
      if (timestampStr == null) return null;
      
      final timestamp = DateTime.fromMillisecondsSinceEpoch(int.parse(timestampStr));
      if (DateTime.now().difference(timestamp) > _searchCacheDuration) {
        // Cache expired, remove it
        await localStorageService.remove(cacheKey);
        await localStorageService.remove(timestampKey);
        return null;
      }
      
      final cachedData = await localStorageService.getJson(cacheKey);
      if (cachedData == null) return null;
      
      final usersJson = cachedData['users'] as List<dynamic>;
      return usersJson
          .map((json) => AccountModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheException(message: 'Failed to get cached search results: $e');
    }
  }

  @override
  Future<void> cacheFeaturedUsers(List<AccountModel> users) async {
    try {
      final timestampKey = '$_featuredUsersKey$_cacheTimestampSuffix';
      
      final usersJson = users.map((user) => user.toJson()).toList();
      
      await localStorageService.setJson(_featuredUsersKey, {
        'users': usersJson,
      });
      
      await localStorageService.setString(
        timestampKey, 
        DateTime.now().millisecondsSinceEpoch.toString(),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to cache featured users: $e');
    }
  }

  @override
  Future<List<AccountModel>?> getCachedFeaturedUsers() async {
    try {
      final timestampKey = '$_featuredUsersKey$_cacheTimestampSuffix';
      
      // Check if cache is still valid
      final timestampStr = await localStorageService.getString(timestampKey);
      if (timestampStr == null) return null;
      
      final timestamp = DateTime.fromMillisecondsSinceEpoch(int.parse(timestampStr));
      if (DateTime.now().difference(timestamp) > _usersCacheDuration) {
        // Cache expired, remove it
        await localStorageService.remove(_featuredUsersKey);
        await localStorageService.remove(timestampKey);
        return null;
      }
      
      final cachedData = await localStorageService.getJson(_featuredUsersKey);
      if (cachedData == null) return null;
      
      final usersJson = cachedData['users'] as List<dynamic>;
      return usersJson
          .map((json) => AccountModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheException(message: 'Failed to get cached featured users: $e');
    }
  }

  @override
  Future<void> cacheRecommendedUsers(List<AccountModel> users) async {
    try {
      final timestampKey = '$_recommendedUsersKey$_cacheTimestampSuffix';
      
      final usersJson = users.map((user) => user.toJson()).toList();
      
      await localStorageService.setJson(_recommendedUsersKey, {
        'users': usersJson,
      });
      
      await localStorageService.setString(
        timestampKey, 
        DateTime.now().millisecondsSinceEpoch.toString(),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to cache recommended users: $e');
    }
  }

  @override
  Future<List<AccountModel>?> getCachedRecommendedUsers() async {
    try {
      final timestampKey = '$_recommendedUsersKey$_cacheTimestampSuffix';
      
      // Check if cache is still valid
      final timestampStr = await localStorageService.getString(timestampKey);
      if (timestampStr == null) return null;
      
      final timestamp = DateTime.fromMillisecondsSinceEpoch(int.parse(timestampStr));
      if (DateTime.now().difference(timestamp) > _usersCacheDuration) {
        // Cache expired, remove it
        await localStorageService.remove(_recommendedUsersKey);
        await localStorageService.remove(timestampKey);
        return null;
      }
      
      final cachedData = await localStorageService.getJson(_recommendedUsersKey);
      if (cachedData == null) return null;
      
      final usersJson = cachedData['users'] as List<dynamic>;
      return usersJson
          .map((json) => AccountModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheException(message: 'Failed to get cached recommended users: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      // Get all keys that start with our cache prefixes
      final allKeys = [
        _featuredUsersKey,
        _recommendedUsersKey,
        '$_featuredUsersKey$_cacheTimestampSuffix',
        '$_recommendedUsersKey$_cacheTimestampSuffix',
      ];
      
      // Remove search cache keys (this is a simplified approach)
      // In a real implementation, you might want to keep track of all search cache keys
      for (final key in allKeys) {
        await localStorageService.remove(key);
      }
    } catch (e) {
      throw CacheException(message: 'Failed to clear cache: $e');
    }
  }
}