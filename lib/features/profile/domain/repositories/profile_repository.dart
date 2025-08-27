// lib/features/profile/domain/repositories/profile_repository.dart
import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/failures.dart';
import 'package:petropal/core/error/exceptions.dart';
import '../entities/account.dart';
import '../entities/user_profile.dart';
import '../entities/follow.dart';
import '../entities/rating.dart';
import '../entities/profile_stats.dart';
import 'dart:io';

abstract class ProfileRepository {
  // Profile management
  Future<Either<Failure, Account>> getProfile(String? accId);
  Future<Either<Failure, UserProfile>> updateProfile(
      Map<String, dynamic> profileData);
  Future<Either<Failure, ProfileStats>> getProfileStats(String? accId);

  // Existing method for mobile
  Future<Either<Failure, Map<String, String>>> uploadProfileAssets({
    File? profilePicture,
    File? backgroundPicture,
  });

  // NEW method for web
  Future<Either<Failure, Map<String, String>>> uploadProfileAssetsWeb({
    Uint8List? profilePictureBytes,
    Uint8List? backgroundPictureBytes,
    String? profilePictureName,
    String? backgroundPictureName,
  });

  // Follow system
  Future<Either<Failure, String>> followUser(String accId);
  Future<Either<Failure, String>> unfollowUser(String accId);
  Future<Either<Failure, bool>> checkFollowStatus(String accId); // NEW METHOD
  Future<Either<Failure, List<Follow>>> getFollowers(String? accId);
  Future<Either<Failure, List<Follow>>> getFollowing(String? accId);

  // Rating system
  Future<Either<Failure, List<Rating>>> getRatings(String? accId);
  Future<Either<Failure, Rating>> createRating({
    required String ratedUserId,
    required int ratingCount,
    String? reviewContent,
  });

  // Search
  Future<Either<Failure, List<Account>>> searchUsers(String query);
}
