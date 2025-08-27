import 'package:dio/dio.dart';
import 'package:petropal/core/error/exceptions.dart';
import '../../domain/entities/auth_entities.dart';
import '../models/auth_models.dart';
import '../../../../core/constants/auth_constants.dart';
import '../../../../core/network/dio_client.dart';

// ===========================
// REMOTE DATA SOURCE
// ===========================

/// Authentication remote data source interface
/// Handles API calls to the Django backend
abstract class AuthRemoteDataSource {
  /// Register a new user
  Future<Map<String, dynamic>> register({
    required String email,
    String? phone,
    required String password,
    String? fullName,
    String? deviceToken,
  });

  /// Login user
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
    String? deviceToken,
  });

  /// Verify OTP
  Future<Map<String, dynamic>> verifyOtp({
    required String accId,
    required String otpCode,
  });

  /// Resend OTP
  Future<Map<String, dynamic>> resendOtp({
    required String accId,
  });

  /// Logout user
  Future<Map<String, dynamic>> logout({
    String? refreshToken,
  });

  /// Refresh access token
  Future<Map<String, dynamic>> refreshToken({
    required String refreshToken,
  });

  /// Get user profile
  Future<Map<String, dynamic>> getProfile();

  /// Update user profile
  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? phone,
  });

  /// Change password
  Future<Map<String, dynamic>> changePassword({
    required String accId,
    required String oldPassword,
    required String newPassword,
  });

  /// Request password reset
  Future<Map<String, dynamic>> requestPasswordReset({
    required String email,
  });

  /// Verify password reset OTP
  Future<Map<String, dynamic>> verifyPasswordResetOtp({
    required String accId,
    required String otpCode,
  });

  /// Confirm password reset
  Future<Map<String, dynamic>> confirmPasswordReset({
    required String accId,
    required String newPassword,
    required String confirmPassword,
  });

  /// Resend password reset OTP
  Future<Map<String, dynamic>> resendPasswordResetOtp({
    required String accId,
  });
}

/// Implementation of AuthRemoteDataSource
/// Uses Dio client to make HTTP requests to Django backend
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient dioClient;

  AuthRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> register({
    required String email,
    String? phone,
    required String password,
    String? fullName,
    String? deviceToken,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.registerEndpoint),
        data: {
          'email': email,
          if (phone != null) 'phone': phone,
          'password': password,
          if (fullName != null) 'full_name': fullName,
          if (deviceToken != null) 'device_token': deviceToken,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
    String? deviceToken,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.loginEndpoint),
        data: {
          'username': username,
          'password': password,
          if (deviceToken != null) 'device_token': deviceToken,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> verifyOtp({
    required String accId,
    required String otpCode,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.verifyOtpEndpoint),
        data: {
          'acc_id': accId,
          'otp_code': otpCode,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> resendOtp({
    required String accId,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.resendOtpEndpoint),
        data: {
          'acc_id': accId,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> logout({
    String? refreshToken,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.logoutEndpoint),
        data: {
          if (refreshToken != null) 'refresh': refreshToken,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> refreshToken({
    required String refreshToken,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.refreshTokenEndpoint),
        data: {
          'refresh': refreshToken,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await dioClient.get(
        AuthConstants.getAuthEndpoint(AuthConstants.profileEndpoint),
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? phone,
  }) async {
    try {
      final response = await dioClient.patch(
        AuthConstants.getAuthEndpoint(AuthConstants.profileEndpoint),
        data: {
          if (fullName != null) 'full_name': fullName,
          if (phone != null) 'phone': phone,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> changePassword({
    required String accId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.changePasswordEndpoint),
        data: {
          'acc_id': accId,
          'old_password': oldPassword,
          'new_password': newPassword,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> requestPasswordReset({
    required String email,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.passwordResetRequestEndpoint),
        data: {
          'email': email,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> verifyPasswordResetOtp({
    required String accId,
    required String otpCode,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.passwordResetVerifyOtpEndpoint),
        data: {
          'acc_id': accId,
          'otp_code': otpCode,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> confirmPasswordReset({
    required String accId,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.passwordResetConfirmEndpoint),
        data: {
          'acc_id': accId,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> resendPasswordResetOtp({
    required String accId,
  }) async {
    try {
      final response = await dioClient.post(
        AuthConstants.getAuthEndpoint(AuthConstants.passwordResetResendOtpEndpoint),
        data: {
          'acc_id': accId,
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle successful response
  Map<String, dynamic> _handleResponse(Response response) {
    if (response.statusCode != null &&
        AuthConstants.isAuthSuccessStatusCode(response.statusCode!)) {
      return response.data as Map<String, dynamic>;
    } else {
      throw ServerException(
        message: 'Unexpected status code: ${response.statusCode}',
        code: response.statusCode,
      );
    }
  }

  /// Handle errors and convert to appropriate exceptions
  Exception _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return TimeoutException(message: 'Request timeout. Please try again.');
        
        case DioExceptionType.connectionError:
          return NetworkException(message: 'Network connection error. Please check your internet connection.');
        
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final message = _extractErrorMessage(error.response?.data);
          
          switch (statusCode) {
            case 400:
              return BadRequestException(message: message);
            case 401:
              return UnauthorizedException(message: message.isEmpty ? 'Session expired. Please login again.' : message);
            case 403:
              return ForbiddenException(message: message.isEmpty ? 'Access denied.' : message);
            case 404:
              return NotFoundException(message: message.isEmpty ? 'Service not found.' : message);
            case 409:
              return ConflictException(message: message.isEmpty ? 'Account already exists with this email.' : message);
            case 422:
              return ValidationException(message: message.isEmpty ? 'Invalid data provided.' : message);
            case 429:
              return RateLimitException(message: message.isEmpty ? 'Too many requests. Please try again later.' : message);
            case 500:
              return InternalServerException(message: message.isEmpty ? 'Server error. Please try again later.' : message);
            default:
              return ServerException(
                message: message.isEmpty ? 'An unexpected error occurred.' : message,
                code: statusCode,
              );
          }
        
        case DioExceptionType.cancel:
          return NetworkException(message: 'Request was cancelled');
        
        case DioExceptionType.badCertificate:
          return NetworkException(message: 'Certificate verification failed. Please check your connection.');
        
        case DioExceptionType.unknown:
        default:
          return NetworkException(message: 'Unknown network error. Please try again.');
      }
    }
    
    return ServerException(message: error.toString());
  }

  /// Extract error message from response data with enhanced logic
  String _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      // Handle Django-style error responses
      
      // Check for non_field_errors (Django REST Framework style)
      if (data['non_field_errors'] is List && (data['non_field_errors'] as List).isNotEmpty) {
        final errors = data['non_field_errors'] as List;
        return errors.first.toString();
      }
      
      // Check for field-specific errors
      if (data['email'] is List && (data['email'] as List).isNotEmpty) {
        final errors = data['email'] as List;
        return 'Email: ${errors.first}';
      }
      
      if (data['password'] is List && (data['password'] as List).isNotEmpty) {
        final errors = data['password'] as List;
        return 'Password: ${errors.first}';
      }
      
      if (data['phone'] is List && (data['phone'] as List).isNotEmpty) {
        final errors = data['phone'] as List;
        return 'Phone: ${errors.first}';
      }
      
      // Check for general error fields
      if (data['error'] != null) {
        if (data['error'] is String) {
          return data['error'];
        } else if (data['error'] is Map) {
          final errorMap = data['error'] as Map;
          return errorMap.values.first?.toString() ?? 'An error occurred';
        }
      }
      
      // Check for detail field (common in Django REST responses)
      if (data['detail'] != null) {
        return data['detail'].toString();
      }
      
      // Check for message field
      if (data['message'] != null) {
        return data['message'].toString();
      }
      
      // Handle validation errors object
      if (data['errors'] is Map) {
        final errors = data['errors'] as Map;
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first.toString();
        } else if (firstError is String) {
          return firstError;
        }
      }
      
      // If all else fails, try to extract any meaningful error message
      for (final key in ['msg', 'description', 'reason', 'info']) {
        if (data[key] != null) {
          return data[key].toString();
        }
      }
    }
    
    // If data is a string, return it directly
    if (data is String && data.isNotEmpty) {
      return data;
    }
    
    return 'An error occurred. Please try again.';
  }
}