// lib/core/error/failures.dart
// Clean version - just re-export from exceptions.dart to avoid duplicates

import 'package:petropal/core/error/exceptions.dart';

export 'exceptions.dart' show 
  Failure, 
  NetworkFailure, 
  ServerFailure, 
  CacheFailure, 
  ValidationFailure, 
  AuthFailure, 
  PermissionFailure, 
  TimeoutFailure, 
  UnexpectedFailure,
  FailureConverter;

// Profile-specific failure types (if needed)
class UnauthorizedFailure extends AuthFailure {
  const UnauthorizedFailure(String message) : super(message: message, code: 401);
}

class NotFoundFailure extends ServerFailure {
  const NotFoundFailure(String message) : super(message: message, code: 404);
}

class ConflictFailure extends ServerFailure {
  const ConflictFailure(String message) : super(message: message, code: 409);
}

class BadRequestFailure extends ValidationFailure {
  const BadRequestFailure(String message) : super(message);
}

class ForbiddenFailure extends AuthFailure {
  const ForbiddenFailure(String message) : super(message: message, code: 403);
}

class InternalServerFailure extends ServerFailure {
  const InternalServerFailure(String message) : super(message: message, code: 500);
}

class RateLimitFailure extends ServerFailure {
  const RateLimitFailure(String message) : super(message: message, code: 429);
}