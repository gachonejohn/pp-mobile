import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/auth_constants.dart';
import 'token_service.dart';

/// Authentication interceptor for Dio HTTP client
/// Automatically adds authorization headers and handles token refresh
class AuthInterceptor extends Interceptor {
  final TokenService tokenService;

  AuthInterceptor({required this.tokenService});

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth for certain endpoints
    if (_shouldSkipAuth(options.path)) {
      handler.next(options);
      return;
    }

    // Get access token
    final accessToken = await tokenService.getAccessToken();
    
    if (accessToken != null && accessToken.isNotEmpty) {
      // Add authorization header
      options.headers['Authorization'] = 'Bearer $accessToken';
      
      if (kDebugMode) {
      }
    }

    handler.next(options);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Handle 401 Unauthorized responses
    if (err.response?.statusCode == 401) {
      if (kDebugMode) {
      }

      // Try to refresh token
      final refreshed = await _tryRefreshToken();
      
      if (refreshed) {
        // Retry the original request with new token
        final retryResponse = await _retryRequest(err.requestOptions);
        if (retryResponse != null) {
          handler.resolve(retryResponse);
          return;
        }
      }
      
      // If refresh failed or retry failed, clear tokens and proceed with error
      await tokenService.clearTokens();
    }

    handler.next(err);
  }

  /// Check if authentication should be skipped for this path
  bool _shouldSkipAuth(String path) {
    final skipAuthPaths = [
      AuthConstants.getAuthEndpoint(AuthConstants.loginEndpoint),
      AuthConstants.getAuthEndpoint(AuthConstants.registerEndpoint),
      AuthConstants.getAuthEndpoint(AuthConstants.passwordResetRequestEndpoint),
      AuthConstants.getAuthEndpoint(AuthConstants.passwordResetVerifyOtpEndpoint),
      AuthConstants.getAuthEndpoint(AuthConstants.passwordResetConfirmEndpoint),
      AuthConstants.getAuthEndpoint(AuthConstants.refreshTokenEndpoint),
    ];

    return skipAuthPaths.any((skipPath) => path.contains(skipPath));
  }

  /// Try to refresh the access token
  Future<bool> _tryRefreshToken() async {
    try {
      final refreshToken = await tokenService.getRefreshToken();
      
      if (refreshToken == null || refreshToken.isEmpty) {
        if (kDebugMode) {
        }
        return false;
      }

      // Check if refresh token is still valid
      if (!tokenService.isTokenValid(refreshToken)) {
        if (kDebugMode) {
        }
        return false;
      }

      // Create a new Dio instance to avoid interceptor recursion
      final dio = Dio();
      
      // Make refresh token request
      final response = await dio.post(
        AuthConstants.getAuthEndpoint(AuthConstants.refreshTokenEndpoint),
        data: {'refresh': refreshToken},
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final newAccessToken = data['access'] as String?;
        final newRefreshToken = data['refresh'] as String?;

        if (newAccessToken != null) {
          // Save new tokens
          await tokenService.saveTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken ?? refreshToken, // Use old refresh token if new one not provided
          );

          if (kDebugMode) {
          }
          
          return true;
        }
      }
    } catch (e) {
      if (kDebugMode) {
      }
    }

    return false;
  }

  /// Retry the original request with new token
  Future<Response?> _retryRequest(RequestOptions requestOptions) async {
    try {
      // Get the new access token
      final newAccessToken = await tokenService.getAccessToken();
      
      if (newAccessToken == null) {
        if (kDebugMode) {
        }
        return null;
      }

      // Update the authorization header
      requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

      // Create a new Dio instance to avoid interceptor recursion
      final dio = Dio();

      // Make the request again
      final response = await dio.request(
        requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: Options(
          method: requestOptions.method,
          headers: requestOptions.headers,
          responseType: requestOptions.responseType,
          contentType: requestOptions.contentType,
          validateStatus: requestOptions.validateStatus,
          receiveTimeout: requestOptions.receiveTimeout,
          sendTimeout: requestOptions.sendTimeout,
        ),
      );

      if (kDebugMode) {
      }

      return response;
    } catch (e) {
      if (kDebugMode) {
      }
      return null;
    }
  }

  /// Check if the request requires authentication
  bool _requiresAuth(RequestOptions options) {
    // Check if the request explicitly opts out of auth
    final skipAuth = options.extra['skipAuth'] as bool?;
    if (skipAuth == true) return false;

    // Check if it's an auth endpoint that doesn't need token
    return !_shouldSkipAuth(options.path);
  }

  /// Add device information to request headers
  void _addDeviceHeaders(RequestOptions options) {
    options.headers.addAll({
      'X-Platform': AuthConstants.authPlatformAndroid, // or get actual platform
      'X-App-Version': AuthConstants.authAppVersion,
      'X-App-Name': AuthConstants.authAppName,
    });
  }

  /// Log request details in debug mode
  void _logRequest(RequestOptions options) {
    if (kDebugMode) {
      if (options.headers.containsKey('Authorization')) {
        final auth = options.headers['Authorization'] as String;
      }
    }
  }

  /// Log response details in debug mode
  void _logResponse(Response response) {
    if (kDebugMode) {
    }
  }

  /// Log error details in debug mode
  void _logError(DioException error) {
    if (kDebugMode) {
    }
  }
}