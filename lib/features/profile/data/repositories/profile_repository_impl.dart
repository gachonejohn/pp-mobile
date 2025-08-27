// lib/features/profile/data/repositories/profile_repository_impl.dart
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'dart:io';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/follow.dart';
import '../../domain/entities/rating.dart';
import '../../domain/entities/profile_stats.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';
import '../datasources/profile_local_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final ProfileLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, Account>> getProfile(String? accId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final profile = await remoteDataSource.getProfile(accId);
          
          // Cache profile if it's the current user's profile (accId is null)
          if (accId == null) {
            await localDataSource.cacheProfile(profile);
          }
          
          return Right(profile);
        } catch (e) {
          // If network call fails and accId is null, try to get from cache
          if (accId == null) {
            final cachedProfile = await localDataSource.getCachedProfile();
            if (cachedProfile != null) {
              return Right(cachedProfile);
            }
          }
          return Left(FailureConverter.convertExceptionToFailure(e));
        }
      } else {
        // No network - try cache only for current user
        if (accId == null) {
          final cachedProfile = await localDataSource.getCachedProfile();
          if (cachedProfile != null) {
            return Right(cachedProfile);
          }
        }
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> updateProfile(Map<String, dynamic> profileData) async {
    try {
      if (await networkInfo.isConnected) {
        final updatedProfile = await remoteDataSource.updateProfile(profileData);
        return Right(updatedProfile);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, ProfileStats>> getProfileStats(String? accId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final stats = await remoteDataSource.getProfileStats(accId);
          
          // Cache stats if it's the current user's stats (accId is null)
          if (accId == null) {
            await localDataSource.cacheProfileStats(stats);
          }
          
          return Right(stats);
        } catch (e) {
          // If network call fails and accId is null, try to get from cache
          if (accId == null) {
            final cachedStats = await localDataSource.getCachedProfileStats();
            if (cachedStats != null) {
              return Right(cachedStats);
            }
          }
          return Left(FailureConverter.convertExceptionToFailure(e));
        }
      } else {
        // No network - try cache only for current user
        if (accId == null) {
          final cachedStats = await localDataSource.getCachedProfileStats();
          if (cachedStats != null) {
            return Right(cachedStats);
          }
        }
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, Map<String, String>>> uploadProfileAssets({
    File? profilePicture,
    File? backgroundPicture,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        final result = await remoteDataSource.uploadProfileAssets(
          profilePicture: profilePicture,
          backgroundPicture: backgroundPicture,
        );
        return Right(result);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }


  // NEW METHOD - For Web uploads
  @override
  Future<Either<Failure, Map<String, String>>> uploadProfileAssetsWeb({
    Uint8List? profilePictureBytes,
    Uint8List? backgroundPictureBytes,
    String? profilePictureName,
    String? backgroundPictureName,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        final result = await remoteDataSource.uploadProfileAssets(
          profilePicture: profilePictureBytes,
          backgroundPicture: backgroundPictureBytes,
          profilePictureName: profilePictureName,
          backgroundPictureName: backgroundPictureName,
        );
        return Right(result);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }


  @override
  Future<Either<Failure, String>> followUser(String accId) async {
    try {
      if (await networkInfo.isConnected) {
        final result = await remoteDataSource.followUser(accId);
        return Right(result);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, String>> unfollowUser(String accId) async {
    try {
      if (await networkInfo.isConnected) {
        final result = await remoteDataSource.unfollowUser(accId);
        return Right(result);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Follow>>> getFollowers(String? accId) async {
    try {
      if (await networkInfo.isConnected) {
        final followers = await remoteDataSource.getFollowers(accId);
        return Right(followers);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }


  
  // NEW METHOD - Check follow status
  @override
  Future<Either<Failure, bool>> checkFollowStatus(String accId) async {
    try {
      if (await networkInfo.isConnected) {
        final result = await remoteDataSource.checkFollowStatus(accId);
        return Right(result);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }


  @override
  Future<Either<Failure, List<Follow>>> getFollowing(String? accId) async {
    try {
      if (await networkInfo.isConnected) {
        final following = await remoteDataSource.getFollowing(accId);
        return Right(following);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Rating>>> getRatings(String? accId) async {
    try {
      if (await networkInfo.isConnected) {
        final ratings = await remoteDataSource.getRatings(accId);
        return Right(ratings);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, Rating>> createRating({
    required String ratedUserId,
    required int ratingCount,
    String? reviewContent,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        final rating = await remoteDataSource.createRating(
          ratedUserId: ratedUserId,
          ratingCount: ratingCount,
          reviewContent: reviewContent,
        );
        return Right(rating);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Account>>> searchUsers(String query) async {
    try {
      if (await networkInfo.isConnected) {
        final users = await remoteDataSource.searchUsers(query);
        return Right(users);
      } else {
        return const Left(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }
}