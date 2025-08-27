// lib/features/profile/domain/usecases/profile_usecase.dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart'; // Profile uses failures

/// Profile-specific UseCase interface
/// Uses failures.dart for error handling
abstract class ProfileUseCase<Type, Params> {
  /// Execute the use case with the given parameters
  /// Returns Either a Failure or the expected Type
  Future<Either<Failure, Type>> call(Params params);
}

/// Profile use case that doesn't require any parameters
abstract class ProfileUseCaseNoParams<Type> {
  /// Execute the use case without parameters
  /// Returns Either a Failure or the expected Type
  Future<Either<Failure, Type>> call();
}

/// No parameters class for profile use cases
class ProfileNoParams {
  const ProfileNoParams();
  
  @override
  bool operator ==(Object other) => other is ProfileNoParams;
  
  @override
  int get hashCode => 0;
  
  @override
  String toString() => 'ProfileNoParams()';
}