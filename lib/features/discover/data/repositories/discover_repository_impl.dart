// lib/features/discover/data/repositories/discover_repository_impl.dart - FIXED
import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/discover_repository.dart';
import '../../../profile/domain/entities/account.dart';
import '../../../profile/data/datasources/profile_remote_datasource.dart';
import '../datasources/discover_local_datasource.dart';

class DiscoverRepositoryImpl implements DiscoverRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final DiscoverLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  DiscoverRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Account>>> searchUsers(String query) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final users = await remoteDataSource.searchUsers(query);
          
          // Cache search results for offline access
          await localDataSource.cacheSearchResults(query, users);
          
          return Right(users);
        } catch (e) {
          // If network call fails, try to get from cache
          final cachedUsers = await localDataSource.getCachedSearchResults(query);
          if (cachedUsers != null && cachedUsers.isNotEmpty) {
            return Right(cachedUsers);
          }
          return Left(FailureConverter.convertExceptionToFailure(e));
        }
      } else {
        // No network - try cache
        final cachedUsers = await localDataSource.getCachedSearchResults(query);
        if (cachedUsers != null && cachedUsers.isNotEmpty) {
          return Right(cachedUsers);
        }
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Account>>> getFeaturedUsers() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          // FIXED: Use dedicated featured users endpoint instead of search with empty query
          final users = await remoteDataSource.getFeaturedUsers();
          
          // Cache featured users
          await localDataSource.cacheFeaturedUsers(users);
          
          return Right(users);
        } catch (e) {
          // If network call fails, try to get from cache
          final cachedUsers = await localDataSource.getCachedFeaturedUsers();
          if (cachedUsers != null && cachedUsers.isNotEmpty) {
            return Right(cachedUsers);
          }
          return Left(FailureConverter.convertExceptionToFailure(e));
        }
      } else {
        // No network - try cache
        final cachedUsers = await localDataSource.getCachedFeaturedUsers();
        if (cachedUsers != null && cachedUsers.isNotEmpty) {
          return Right(cachedUsers);
        }
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Account>>> getRecommendedUsers() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          // For recommended users, we can still use featured users endpoint
          // and apply recommendation logic client-side
          final users = await remoteDataSource.getFeaturedUsers();
          
          // Apply some basic filtering/recommendation logic
          final recommendedUsers = _applyRecommendationLogic(users);
          
          // Cache recommended users
          //await localDataSource.cacheRecommendedUsers(recommendedUsers);
          
          return Right(recommendedUsers);
        } catch (e) {
          // If network call fails, try to get from cache
          final cachedUsers = await localDataSource.getCachedRecommendedUsers();
          if (cachedUsers != null && cachedUsers.isNotEmpty) {
            return Right(cachedUsers);
          }
          return Left(FailureConverter.convertExceptionToFailure(e));
        }
      } else {
        // No network - try cache
        final cachedUsers = await localDataSource.getCachedRecommendedUsers();
        if (cachedUsers != null && cachedUsers.isNotEmpty) {
          return Right(cachedUsers);
        }
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Account>>> getUsersByLocation(String location) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          // Search users by location
          final users = await remoteDataSource.searchUsers(location);
          
          // Filter users that actually have the location in their profile
          final locationUsers = users.where((user) {
            final profile = user.profile;
            return profile != null && 
                   (profile.location?.toLowerCase().contains(location.toLowerCase()) == true ||
                    profile.city?.toLowerCase().contains(location.toLowerCase()) == true ||
                    profile.country?.toLowerCase().contains(location.toLowerCase()) == true);
          }).toList();
          
          return Right(locationUsers);
        } catch (e) {
          return Left(FailureConverter.convertExceptionToFailure(e));
        }
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Account>>> getUsersByInterests(List<String> interests) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          // Search for users based on interests
          final allUsers = <Account>[];
          
          // Search for each interest
          for (final interest in interests) {
            final users = await remoteDataSource.searchUsers(interest);
            allUsers.addAll(users);
          }
          
          // Remove duplicates and filter by actual interests
          final uniqueUsers = <String, Account>{};
          for (final user in allUsers) {
            final profile = user.profile;
            if (profile != null && profile.interests.isNotEmpty) {
              // Check if user has any of the specified interests
              final hasMatchingInterest = interests.any((interest) =>
                profile.interests.any((userInterest) =>
                  userInterest.toLowerCase().contains(interest.toLowerCase())
                )
              );
              
              if (hasMatchingInterest) {
                uniqueUsers[user.accId] = user;
              }
            }
          }
          
          return Right(uniqueUsers.values.toList());
        } catch (e) {
          return Left(FailureConverter.convertExceptionToFailure(e));
        }
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Account>>> getVerifiedUsers() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          // Get all users and filter verified ones
          final users = await remoteDataSource.getFeaturedUsers();
          final verifiedUsers = users.where((user) => user.isVerified).toList();
          
          return Right(verifiedUsers);
        } catch (e) {
          return Left(FailureConverter.convertExceptionToFailure(e));
        }
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Account>>> getTopRatedUsers() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          // Get all users and sort by rating
          final users = await remoteDataSource.getFeaturedUsers();
          
          // Sort by average rating (descending) and then by ratings count
          final topRatedUsers = users.where((user) => user.averageRating > 0).toList()
            ..sort((a, b) {
              final ratingComparison = b.averageRating.compareTo(a.averageRating);
              if (ratingComparison != 0) return ratingComparison;
              return b.ratingsCount.compareTo(a.ratingsCount);
            });
          
          // Take top 20 users
          return Right(topRatedUsers.take(20).toList());
        } catch (e) {
          return Left(FailureConverter.convertExceptionToFailure(e));
        }
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Account>>> getRecentlyJoinedUsers() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          // Get all users and sort by creation date
          final users = await remoteDataSource.getFeaturedUsers();
          
          // Sort by creation date (most recent first)
          final recentUsers = users
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          
          // Take the 10 most recent users
          return Right(recentUsers.take(10).toList());
        } catch (e) {
          return Left(FailureConverter.convertExceptionToFailure(e));
        }
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> clearCache() async {
    try {
      await localDataSource.clearCache();
      return const Right(null);
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  /// Apply basic recommendation logic
  List<Account> _applyRecommendationLogic(List<Account> users) {
    // Basic recommendation logic:
    // 1. Prioritize verified users
    // 2. Prioritize users with higher ratings
    // 3. Prioritize users with more followers
    // 4. Shuffle the rest to provide variety
    
    final verifiedUsers = users.where((user) => user.isVerified).toList();
    final unverifiedUsers = users.where((user) => !user.isVerified).toList();
    
    // Sort verified users by rating and followers
    verifiedUsers.sort((a, b) {
      final ratingComparison = b.averageRating.compareTo(a.averageRating);
      if (ratingComparison != 0) return ratingComparison;
      return b.followersCount.compareTo(a.followersCount);
    });
    
    // Sort unverified users by rating and followers
    unverifiedUsers.sort((a, b) {
      final ratingComparison = b.averageRating.compareTo(a.averageRating);
      if (ratingComparison != 0) return ratingComparison;
      return b.followersCount.compareTo(a.followersCount);
    });
    
    // Combine lists: verified users first, then unverified
    final recommendedUsers = <Account>[];
    recommendedUsers.addAll(verifiedUsers);
    recommendedUsers.addAll(unverifiedUsers);
    
    // Take a reasonable number for recommendations
    return recommendedUsers.take(15).toList();
  }
}