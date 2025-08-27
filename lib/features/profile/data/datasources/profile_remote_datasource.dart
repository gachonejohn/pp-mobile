// lib/features/profile/data/datasources/profile_remote_datasource.dart
import 'package:dio/dio.dart';
import 'dart:io';
import 'dart:typed_data'; // For Uint8List
import 'package:flutter/foundation.dart'; // For kIsWeb
import '../../../../core/network/dio_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/account_model.dart';
import '../models/user_profile_model.dart';
import '../models/follow_model.dart';
import '../models/rating_model.dart';
import '../models/profile_stats_model.dart';

abstract class ProfileRemoteDataSource {
  Future<AccountModel> getProfile(String? accId);
  Future<UserProfileModel> updateProfile(Map<String, dynamic> profileData);
  Future<ProfileStatsModel> getProfileStats(String? accId);
  Future<Map<String, String>> uploadProfileAssets({
    dynamic profilePicture, // Changed to dynamic to accept both File and Uint8List
    dynamic backgroundPicture, // Changed to dynamic to accept both File and Uint8List
    String? profilePictureName,
    String? backgroundPictureName,
  });
  Future<String> followUser(String accId);
  Future<String> unfollowUser(String accId);
  Future<List<FollowModel>> getFollowers(String? accId);
  Future<List<FollowModel>> getFollowing(String? accId);
  Future<List<RatingModel>> getRatings(String? accId);
  Future<bool> checkFollowStatus(String accId);
  Future<RatingModel> createRating({
    required String ratedUserId,
    required int ratingCount,
    String? reviewContent,
  });
  Future<List<AccountModel>> searchUsers(String query);
  Future<List<AccountModel>> getFeaturedUsers();

}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final DioClient dioClient;

  ProfileRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<AccountModel> getProfile(String? accId) async {
    try {
      // FIXED: Use correct endpoint structure matching Django URLs
      // Backend has /profile/, so we use /profile/
      final String endpoint = accId != null 
          ? '/profile/$accId/' 
          : '/profile/';
      
      final response = await dioClient.get(endpoint);
      
      if (response.statusCode == 200) {
        return AccountModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException(
          message: 'Failed to get profile',
          code: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw NetworkException(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

  @override
  Future<UserProfileModel> updateProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await dioClient.patch(
        '/update/profile/',
        data: profileData,
      );
      
      if (response.statusCode == 200) {
        return UserProfileModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException(
          message: 'Failed to update profile',
          code: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw NetworkException(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

  @override
  Future<ProfileStatsModel> getProfileStats(String? accId) async {
    try {
      final String endpoint = accId != null 
          ? '/profile/stats/$accId/' 
          : '/profile/stats/';
      
      final response = await dioClient.get(endpoint);
      
      if (response.statusCode == 200) {
        return ProfileStatsModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException(
          message: 'Failed to get profile stats',
          code: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw NetworkException(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

    @override
  Future<Map<String, String>> uploadProfileAssets({
    dynamic profilePicture,
    dynamic backgroundPicture,
    String? profilePictureName,
    String? backgroundPictureName,
  }) async {
    try {
      final formData = FormData();
      
      // FIXED: Handle both File (mobile) and Uint8List (web)
      if (profilePicture != null) {
        MultipartFile multipartFile;
        
        if (kIsWeb) {
          // For Flutter Web - use bytes
          if (profilePicture is Uint8List) {
            multipartFile = MultipartFile.fromBytes(
              profilePicture,
              filename: profilePictureName ?? 'profile_picture.jpg',
            );
          } else {
            throw const ValidationException(message: 'Invalid profile picture format for web');
          }
        } else {
          // For Mobile - use file
          if (profilePicture is File) {
            multipartFile = await MultipartFile.fromFile(
              profilePicture.path,
              filename: profilePicture.path.split('/').last,
            );
          } else {
            throw const ValidationException(message: 'Invalid profile picture format for mobile');
          }
        }
        
        formData.files.add(MapEntry('profile_picture', multipartFile));
      }
      
      if (backgroundPicture != null) {
        MultipartFile multipartFile;
        
        if (kIsWeb) {
          // For Flutter Web - use bytes
          if (backgroundPicture is Uint8List) {
            multipartFile = MultipartFile.fromBytes(
              backgroundPicture,
              filename: backgroundPictureName ?? 'background_picture.jpg',
            );
          } else {
            throw const ValidationException(message: 'Invalid background picture format for web');
          }
        } else {
          // For Mobile - use file
          if (backgroundPicture is File) {
            multipartFile = await MultipartFile.fromFile(
              backgroundPicture.path,
              filename: backgroundPicture.path.split('/').last,
            );
          } else {
            throw const ValidationException(message: 'Invalid background picture format for mobile');
          }
        }
        
        formData.files.add(MapEntry('background_picture', multipartFile));
      }
      
      final response = await dioClient.post(
        '/upload-profiles/',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          headers: {
            'Accept': 'application/json',
          },
        ),
      );
      
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return {
          'profile_picture_url': data['profile_picture_url'] as String? ?? '',
          'background_picture_url': data['background_picture_url'] as String? ?? '',
          'message': data['message'] as String? ?? 'Upload successful',
        };
      } else {
        throw ServerException(
          message: 'Failed to upload profile assets',
          code: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw NetworkException(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

  @override
  Future<String> followUser(String accId) async {
    try {
      final response = await dioClient.post('/follow/$accId/');
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return data['message'] as String? ?? 'Successfully followed user';
      } else {
        throw ServerException(
          message: 'Failed to follow user',
          code: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw NetworkException(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

  // Replace the unfollowUser method in ProfileRemoteDataSourceImpl with this:

@override
Future<String> unfollowUser(String accId) async {
  try {
    final response = await dioClient.delete('/unfollow/$accId/');
    
    if (response.statusCode == 200) {
      final data = response.data as Map<String, dynamic>;
      final message = data['message'] as String? ?? 'Successfully unfollowed user';
      return message;
    } else {
      throw ServerException(
        message: 'Failed to unfollow user',
        code: response.statusCode,
      );
    }
  } on DioException catch (e) {
    
    // Handle 400 error specifically for "not following" case
    if (e.response?.statusCode == 400) {
      final errorData = e.response?.data as Map<String, dynamic>?;
      final errorMessage = errorData?['error'] as String? ?? 'Bad request';
      
      // If the error is about not following, throw a specific exception
      if (errorMessage.toLowerCase().contains('not following')) {
      }
    }
    
    if (e.error is AppException) {
      throw e.error as AppException;
    }
    throw NetworkException(message: e.message ?? 'Network error occurred');
  } catch (e) {
    throw ServerException(message: 'Unexpected error: $e');
  }
}


  // Add this method to ProfileRemoteDataSourceImpl class

// NEW METHOD: Check follow status using the existing /following/ endpoint
 // Replace the checkFollowStatus method in ProfileRemoteDataSourceImpl with this:

@override
Future<bool> checkFollowStatus(String accId) async {
  try {
    
    // Get current user's following list
    final response = await dioClient.get('/following/');
    
    if (response.statusCode == 200) {
      
      // Handle paginated response structure
      List<dynamic> following = [];
      
      if (response.data is Map<String, dynamic>) {
        final Map<String, dynamic> responseData = response.data as Map<String, dynamic>;
        
        // Check if it's a paginated response (has 'results' field)
        if (responseData.containsKey('results')) {
          following = responseData['results'] as List<dynamic>? ?? [];
        }
      } else if (response.data is List<dynamic>) {
        // Fallback: If it's a direct array (non-paginated)
        following = response.data as List<dynamic>;
      }
      
      // Check if the accId exists in the following list
      final isFollowing = following.any((follow) {
        final followData = follow as Map<String, dynamic>;
        
        // Based on your API response structure, check the following_info.acc_id
        final followingInfo = followData['following_info'] as Map<String, dynamic>?;
        final followingAccId = followingInfo?['acc_id'] as String?;
        
        return followingAccId == accId;
      });
      
      return isFollowing;
    } else {
      throw ServerException(
        message: 'Failed to check follow status',
        code: response.statusCode,
      );
    }
  } on DioException catch (e) {
    if (e.error is AppException) {
      throw e.error as AppException;
    }
    throw NetworkException(message: e.message ?? 'Network error occurred');
  } catch (e) {
    throw ServerException(message: 'Unexpected error: $e');
  }
}



  @override
  Future<List<FollowModel>> getFollowers(String? accId) async {
    try {
      final String endpoint = accId != null 
          ? '/followers/$accId/' 
          : '/followers/';
      
      final response = await dioClient.get(endpoint);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data.map((json) => FollowModel.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw ServerException(
          message: 'Failed to get followers',
          code: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw NetworkException(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

  @override
  Future<List<FollowModel>> getFollowing(String? accId) async {
    try {
      final String endpoint = accId != null 
          ? '/following/$accId/' 
          : '/following/';
      
      final response = await dioClient.get(endpoint);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data.map((json) => FollowModel.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw ServerException(
          message: 'Failed to get following',
          code: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw NetworkException(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

  // lib/features/profile/data/datasources/profile_remote_datasource.dart
// COMPLETE FIXED VERSION - Replace the existing getRatings method with this:

@override
Future<List<RatingModel>> getRatings(String? accId) async {
  try {
    final String endpoint = accId != null 
        ? '/ratings/$accId/' 
        : '/ratings/';
    
    
    final response = await dioClient.get(endpoint);
    
    if (response.statusCode == 200) {
      
      // FIXED: Handle paginated response structure from Django REST framework
      if (response.data is Map<String, dynamic>) {
        final Map<String, dynamic> responseData = response.data as Map<String, dynamic>;
        
        // Check if it's a paginated response (has 'results' field)
        if (responseData.containsKey('results')) {
          final List<dynamic> results = responseData['results'] as List<dynamic>? ?? [];
          
          return results.map((json) => RatingModel.fromJson(json as Map<String, dynamic>)).toList();
        }
      }
      
      // Fallback: If it's a direct array (non-paginated)
      if (response.data is List<dynamic>) {
        final List<dynamic> data = response.data as List<dynamic>;
        
        return data.map((json) => RatingModel.fromJson(json as Map<String, dynamic>)).toList();
      }
      
      // If neither structure matches, return empty list
      return [];
      
    } else {
      throw ServerException(
        message: 'Failed to get ratings',
        code: response.statusCode,
      );
    }
  } on DioException catch (e) {
    if (e.error is AppException) {
      throw e.error as AppException;
    }
    throw NetworkException(message: e.message ?? 'Network error occurred');
  } catch (e) {
    throw ServerException(message: 'Unexpected error: $e');
  }
}

  @override
  Future<RatingModel> createRating({
    required String ratedUserId,
    required int ratingCount,
    String? reviewContent,
  }) async {
    try {
      final data = {
        'rated': ratedUserId,
        'rating_count': ratingCount,
        if (reviewContent != null) 'review_content': reviewContent,
      };
      
      final response = await dioClient.post(
        '/create/rating/',
        data: data,
      );
      
      if (response.statusCode == 201) {
        return RatingModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException(
          message: 'Failed to create rating',
          code: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw NetworkException(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

  @override
  Future<List<AccountModel>> searchUsers(String query) async {
    try {
      final response = await dioClient.get(
        '/search/',
        queryParameters: {'q': query},
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data.map((json) => AccountModel.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw ServerException(
          message: 'Failed to search users',
          code: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw NetworkException(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

  // In the ProfileRemoteDataSourceImpl class, add this method:

@override
Future<List<AccountModel>> getFeaturedUsers() async {
  try {
    
    final response = await dioClient.get('/featured-users/');
    
    if (response.statusCode == 200) {
      
      final List<dynamic> data = response.data as List<dynamic>;
      
      return data.map((json) => AccountModel.fromJson(json as Map<String, dynamic>)).toList();
    } else {
      throw ServerException(
        message: 'Failed to get featured users',
        code: response.statusCode,
      );
    }
  } on DioException catch (e) {
    if (e.error is AppException) {
      throw e.error as AppException;
    }
    throw NetworkException(message: e.message ?? 'Network error occurred');
  } catch (e) {
    throw ServerException(message: 'Unexpected error: $e');
  }
}
}