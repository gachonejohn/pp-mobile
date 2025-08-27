// lib/core/network/dio_client.dart
import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../services/auth_interceptor.dart';
import 'package:flutter/foundation.dart';
import '../error/exceptions.dart';

/// HTTP client wrapper using Dio
/// Provides configured HTTP client with interceptors and error handling
class DioClient {
  late final Dio _dio;
  final AuthInterceptor authInterceptor;
  final String? baseUrl;

  DioClient({
    required this.authInterceptor,
    this.baseUrl,
  }) {
    _dio = Dio();
    _configureDio();
  }

  /// Get the configured Dio instance
  Dio get dio => _dio;

  /// Configure Dio with base settings and interceptors
  void _configureDio() {
    // Base options with proper base URL - FIXED to handle different base URLs
    final effectiveBaseUrl = baseUrl ?? AppConstants.baseUrl;
    
    
    _dio.options = BaseOptions(
      baseUrl: effectiveBaseUrl,
      connectTimeout: Duration(milliseconds: AppConstants.connectTimeout),
      receiveTimeout: Duration(milliseconds: AppConstants.receiveTimeout),
      sendTimeout: Duration(milliseconds: AppConstants.receiveTimeout),
      headers: {
        // FIX: REMOVE problematic Content-Type!
        // 'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) => status! < 500,
    );

    // Add auth interceptor first
    _dio.interceptors.add(authInterceptor);
    
    // Add logging interceptor in debug mode
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: true,
          responseHeader: true,
          error: true,
          logPrint: (object) {
          },
        ),
      );
    }

    // Add enhanced error handling interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (error, handler) {
          final convertedError = _handleDioError(error);
          handler.reject(DioException(
            requestOptions: error.requestOptions,
            error: convertedError,
            type: error.type,
            response: error.response,
            message: convertedError.message,
          ));
        },
      ),
    );
  }

  /// Enhanced Dio error handling with specific exception conversion
  AppException _handleDioError(DioException error) {
    
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return const TimeoutException(
          message: 'Connection timeout. Please check your internet connection and try again.',
        );
        
      case DioExceptionType.sendTimeout:
        return const TimeoutException(
          message: 'Request timeout. Please try again.',
        );
        
      case DioExceptionType.receiveTimeout:
        return const TimeoutException(
          message: 'Server response timeout. Please try again.',
        );
        
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode ?? 0;
        final responseData = error.response?.data;
        
        // Try to extract error message from response
        String errorMessage = _extractErrorMessage(responseData);
        
        switch (statusCode) {
          case 400:
            return BadRequestException(message: errorMessage);
          case 401:
            return UnauthorizedException(message: errorMessage);
          case 403:
            return ForbiddenException(message: errorMessage);
          case 404:
            return NotFoundException(message: errorMessage);
          case 409:
            return ConflictException(message: errorMessage);
          case 422:
            return ValidationException(message: errorMessage);
          case 429:
            return RateLimitException(message: errorMessage);
          case 500:
          case 502:
          case 503:
          case 504:
            return InternalServerException(message: errorMessage);
          default:
            return ServerException(message: errorMessage, code: statusCode);
        }
        
      case DioExceptionType.cancel:
        return const NetworkException(
          message: 'Request was cancelled',
        );
        
      case DioExceptionType.connectionError:
        
        // Check for specific connection issues
        final errorString = error.error?.toString().toLowerCase() ?? '';
        
        if (errorString.contains('xmlhttprequest onerror')) {
          return const NetworkException(
            message: 'Connection blocked by browser security policy. This may be due to CORS restrictions or SSL certificate issues.',
          );
        } else if (errorString.contains('network is unreachable') || 
                   errorString.contains('no route to host')) {
          return const NetworkException(
            message: 'Network unreachable. Please check your internet connection.',
          );
        } else if (errorString.contains('certificate') || 
                   errorString.contains('ssl') || 
                   errorString.contains('tls')) {
          return const NetworkException(
            message: 'Secure connection failed. Please try again.',
          );
        } else {
          return const NetworkException(
            message: 'Network connection error. Please check your internet connection.',
          );
        }
        
      case DioExceptionType.badCertificate:
        return const NetworkException(
          message: 'SSL certificate error. Please check your connection.',
        );
        
      case DioExceptionType.unknown:
      default:
        final errorString = error.error?.toString().toLowerCase() ?? '';
        
        if (errorString.contains('socketexception') || 
            errorString.contains('network')) {
          return const NetworkException(
            message: 'Network connection error. Please check your internet connection.',
          );
        } else {
          return NetworkException(
            message: 'An unexpected error occurred: ${error.message ?? "Unknown error"}',
          );
        }
    }
  }

  /// Extract error message from response data with enhanced logic
  String _extractErrorMessage(dynamic data) {
    
    if (data is Map<String, dynamic>) {
      // CRITICAL FIX: Handle Django REST Framework field errors format
      // Format: {"field_name": ["error message"]} 
      // Example: {"email": ["account with this email address already exists."]}
      for (final key in data.keys) {
        final value = data[key];
        if (value is List && value.isNotEmpty) {
          // Return the error message directly without field name prefix
          return value.first.toString();
        }
      }
      
      // Handle non_field_errors common in Django REST Framework
      if (data['non_field_errors'] is List && (data['non_field_errors'] as List).isNotEmpty) {
        return (data['non_field_errors'] as List).first.toString();
      }
      
      // Check for common error message fields in different API formats
      if (data['message'] != null) {
        return data['message'].toString();
      }
      
      if (data['detail'] != null) {
        return data['detail'].toString();
      }
      
      if (data['error'] != null) {
        if (data['error'] is String) {
          return data['error'];
        } else if (data['error'] is Map) {
          final errorMap = data['error'] as Map;
          if (errorMap.isNotEmpty) {
            final firstKey = errorMap.keys.first;
            final firstValue = errorMap[firstKey];
            if (firstValue is List && firstValue.isNotEmpty) {
              return firstValue.first.toString();
            } else if (firstValue != null) {
              return firstValue.toString();
            }
          }
        }
      }
      
      // Look for any field that might contain an error message
      for (final key in ['msg', 'description', 'reason', 'info']) {
        if (data[key] != null) {
          return data[key].toString();
        }
      }
    } else if (data is String && data.isNotEmpty) {
      // If data is a string, return it directly
      return data;
    }
    
    // Default error message if nothing else found
    return 'An unexpected error occurred. Please try again.';
  }

  /// GET request with enhanced error handling
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// POST request with enhanced error handling
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      if (data != null) {
      }
      // DO NOT set Content-Type for FormData, let Dio handle it!
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// PUT request with enhanced error handling
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      // DO NOT set Content-Type for FormData, let Dio handle it!
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// PATCH request with enhanced error handling
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// DELETE request with enhanced error handling
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Download file with enhanced error handling
  Future<Response> download(
    String urlPath,
    String savePath, {
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool deleteOnError = true,
    String lengthHeader = Headers.contentLengthHeader,
    Options? options,
  }) async {
    try {
      return await _dio.download(
        urlPath,
        savePath,
        onReceiveProgress: onReceiveProgress,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        deleteOnError: deleteOnError,
        lengthHeader: lengthHeader,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }
}