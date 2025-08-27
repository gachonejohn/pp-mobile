import 'package:equatable/equatable.dart';
import 'package:petropal/core/error/failures.dart';

/// Base class for all failures in the application
/// Provides a consistent way to handle errors across layers
abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Server-related failures
/// Occurs when the backend returns an error
class ServerFailure extends Failure {
  const ServerFailure({
    required String message,
    int? code,
  }) : super(message: message, code: code);

  @override
  String toString() => 'ServerFailure(message: $message, code: $code)';
}

/// Network-related failures
/// Occurs when there's no internet connection or network issues
class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message: message);

  @override
  String toString() => 'NetworkFailure(message: $message)';
}

/// Cache-related failures
/// Occurs when local storage operations fail
class CacheFailure extends Failure {
  const CacheFailure(String message) : super(message: message);

  @override
  String toString() => 'CacheFailure(message: $message)';
}

/// Validation-related failures
/// Occurs when input validation fails
class ValidationFailure extends Failure {
  const ValidationFailure(String message) : super(message: message);

  @override
  String toString() => 'ValidationFailure(message: $message)';
}

/// Authentication-related failures
/// Occurs when authentication operations fail
class AuthFailure extends Failure {
  const AuthFailure({
    required String message,
    int? code,
  }) : super(message: message, code: code);

  @override
  String toString() => 'AuthFailure(message: $message, code: $code)';
}

/// Permission-related failures
/// Occurs when user doesn't have required permissions
class PermissionFailure extends Failure {
  const PermissionFailure(String message) : super(message: message);

  @override
  String toString() => 'PermissionFailure(message: $message)';
}

/// Timeout-related failures
/// Occurs when operations exceed timeout limits
class TimeoutFailure extends Failure {
  const TimeoutFailure(String message) : super(message: message);

  @override
  String toString() => 'TimeoutFailure(message: $message)';
}

/// Unexpected failures
/// Occurs when an unexpected error happens
class UnexpectedFailure extends Failure {
  const UnexpectedFailure(String message) : super(message: message);

  @override
  String toString() => 'UnexpectedFailure(message: $message)';
}

// ===========================
// EXCEPTIONS
// ===========================

/// Base class for all exceptions in the application
/// Used in the data layer to represent specific error cases
abstract class AppException implements Exception {
  final String message;
  final int? code;

  const AppException({required this.message, this.code});

  @override
  String toString() => '$runtimeType(message: $message, code: $code)';
}

/// Server exception
/// Thrown when the server returns an error response
class ServerException extends AppException {
  const ServerException({
    required String message,
    int? code,
  }) : super(message: message, code: code);
}

/// Network exception
/// Thrown when there are network connectivity issues
class NetworkException extends AppException {
  const NetworkException({
    required String message,
    int? code,
  }) : super(message: message, code: code);
}

/// Cache exception
/// Thrown when local storage operations fail
class CacheException extends AppException {
  const CacheException({
    required String message,
    int? code,
  }) : super(message: message, code: code);
}

/// Authentication exception
/// Thrown when authentication operations fail
class AuthException extends AppException {
  const AuthException({
    required String message,
    int? code,
  }) : super(message: message, code: code);
}

/// Validation exception
/// Thrown when input validation fails
class ValidationException extends AppException {
  const ValidationException({
    required String message,
    int? code = 422,
  }) : super(message: message, code: code);
}

/// Format exception
/// Thrown when data format is incorrect
class FormatException extends AppException {
  const FormatException({
    required String message,
    int? code,
  }) : super(message: message, code: code);
}

/// Timeout exception
/// Thrown when operations exceed timeout limits
class TimeoutException extends AppException {
  const TimeoutException({
    required String message,
    int? code,
  }) : super(message: message, code: code);
}

/// Unauthorized exception
/// Thrown when user is not authorized to perform an action
class UnauthorizedException extends AppException {
  const UnauthorizedException({
    String message = 'Unauthorized access',
    int? code = 401,
  }) : super(message: message, code: code);
}

/// Forbidden exception
/// Thrown when user doesn't have permission to access a resource
class ForbiddenException extends AppException {
  const ForbiddenException({
    String message = 'Access forbidden',
    int? code = 403,
  }) : super(message: message, code: code);
}

/// Not found exception
/// Thrown when a requested resource is not found
class NotFoundException extends AppException {
  const NotFoundException({
    String message = 'Resource not found',
    int? code = 404,
  }) : super(message: message, code: code);
}

/// Rate limit exception
/// Thrown when rate limit is exceeded
class RateLimitException extends AppException {
  const RateLimitException({
    String message = 'Rate limit exceeded',
    int? code = 429,
  }) : super(message: message, code: code);
}

/// Internal server exception
/// Thrown when server encounters an internal error
class InternalServerException extends AppException {
  const InternalServerException({
    String message = 'Internal server error',
    int? code = 500,
  }) : super(message: message, code: code);
}

/// Bad request exception
/// Thrown when the request is malformed
class BadRequestException extends AppException {
  const BadRequestException({
    String message = 'Bad request',
    int? code = 400,
  }) : super(message: message, code: code);
}

/// Conflict exception
/// Thrown when there's a conflict with the current state
class ConflictException extends AppException {
  const ConflictException({
    String message = 'Conflict with current state',
    int? code = 409,
  }) : super(message: message, code: code);
}

/// Helper methods to convert exceptions to failures
// In exceptions.dart
class FailureConverter {
  /// Convert any exception to appropriate failure
  static Failure convertExceptionToFailure(dynamic exception) {
    if (exception is ServerException) {
      return ServerFailure(message: exception.message, code: exception.code);
    } else if (exception is NetworkException) {
      return NetworkFailure(exception.message);
    } else if (exception is CacheException) {
      return CacheFailure(exception.message);
    } else if (exception is AuthException) {
      return AuthFailure(message: exception.message, code: exception.code);
    } else if (exception is ValidationException) {
      return ValidationFailure(exception.message);
    } else if (exception is TimeoutException) {
      return TimeoutFailure(exception.message);
    } else if (exception is UnauthorizedException) {
      return UnauthorizedFailure(exception.message);
    } else if (exception is ForbiddenException) {
      return ForbiddenFailure(exception.message);
    } else if (exception is NotFoundException) {
      return NotFoundFailure(exception.message);
    } else if (exception is RateLimitException) {
      return RateLimitFailure(exception.message);
    } else if (exception is InternalServerException) {
      return InternalServerFailure(exception.message);
    } else if (exception is BadRequestException) {
      return BadRequestFailure(exception.message);
    } else if (exception is ConflictException) {
      return ConflictFailure(exception.message);
    } else if (exception is FormatException) {
      return ValidationFailure(exception.message);
    } else {
      return UnexpectedFailure(exception.toString());
    }
  }
}