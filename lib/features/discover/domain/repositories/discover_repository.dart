// lib/features/discover/domain/repositories/discover_repository.dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../profile/domain/entities/account.dart';

abstract class DiscoverRepository {
  /// Search users by query (name, email, company)
  Future<Either<Failure, List<Account>>> searchUsers(String query);
  
  /// Get featured users (promoted/highlighted users)
  Future<Either<Failure, List<Account>>> getFeaturedUsers();
  
  /// Get recommended users based on user preferences and behavior
  Future<Either<Failure, List<Account>>> getRecommendedUsers();
  
  /// Get users by specific location
  Future<Either<Failure, List<Account>>> getUsersByLocation(String location);
  
  /// Get users by interests/services
  Future<Either<Failure, List<Account>>> getUsersByInterests(List<String> interests);
  
  /// Get verified users only
  Future<Either<Failure, List<Account>>> getVerifiedUsers();
  
  /// Get top-rated users
  Future<Either<Failure, List<Account>>> getTopRatedUsers();
  
  /// Get recently joined users
  Future<Either<Failure, List<Account>>> getRecentlyJoinedUsers();
  
  /// Clear all cached data
  Future<Either<Failure, void>> clearCache();
}