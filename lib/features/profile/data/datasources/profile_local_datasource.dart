// lib/features/profile/data/datasources/profile_local_datasource.dart
import 'dart:convert';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/error/exceptions.dart';
import '../models/account_model.dart';
import '../models/profile_stats_model.dart';

abstract class ProfileLocalDataSource {
  Future<void> cacheProfile(AccountModel profile);
  Future<AccountModel?> getCachedProfile();
  Future<void> cacheProfileStats(ProfileStatsModel stats);
  Future<ProfileStatsModel?> getCachedProfileStats();
  Future<void> clearProfileCache();
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  final LocalStorageService localStorageService;
  
  static const String _profileKey = 'cached_profile';
  static const String _profileStatsKey = 'cached_profile_stats';

  ProfileLocalDataSourceImpl({required this.localStorageService});

  @override
  Future<void> cacheProfile(AccountModel profile) async {
    try {
      await localStorageService.setJson(_profileKey, profile.toJson());
    } catch (e) {
      throw CacheException(message: 'Failed to cache profile: $e');
    }
  }

  @override
  Future<AccountModel?> getCachedProfile() async {
    try {
      final profileJson = await localStorageService.getJson(_profileKey);
      if (profileJson != null) {
        return AccountModel.fromJson(profileJson);
      }
      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get cached profile: $e');
    }
  }

  @override
  Future<void> cacheProfileStats(ProfileStatsModel stats) async {
    try {
      await localStorageService.setJson(_profileStatsKey, stats.toJson());
    } catch (e) {
      throw CacheException(message: 'Failed to cache profile stats: $e');
    }
  }

  @override
  Future<ProfileStatsModel?> getCachedProfileStats() async {
    try {
      final statsJson = await localStorageService.getJson(_profileStatsKey);
      if (statsJson != null) {
        return ProfileStatsModel.fromJson(statsJson);
      }
      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get cached profile stats: $e');
    }
  }

  @override
  Future<void> clearProfileCache() async {
    try {
      await localStorageService.remove(_profileKey);
      await localStorageService.remove(_profileStatsKey);
    } catch (e) {
      throw CacheException(message: 'Failed to clear profile cache: $e');
    }
  }
}