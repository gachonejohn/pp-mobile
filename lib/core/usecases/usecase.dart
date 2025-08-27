import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';

/// Base interface for all use cases in the application
/// Follows the clean architecture pattern
/// 
/// Type parameters:
/// - [Type]: The return type of the use case
/// - [Params]: The parameters required by the use case
abstract class UseCase<Type, Params> {
  /// Execute the use case with the given parameters
  /// Returns Either a Failure or the expected Type
  Future<Either<Failure, Type>> call(Params params);
}

/// Use case that doesn't require any parameters
/// Used when the operation doesn't need input parameters
abstract class UseCaseNoParams<Type> {
  /// Execute the use case without parameters
  /// Returns Either a Failure or the expected Type
  Future<Either<Failure, Type>> call();
}

/// Synchronous use case interface
/// For operations that don't require async operations
abstract class SyncUseCase<Type, Params> {
  /// Execute the synchronous use case with the given parameters
  /// Returns Either a Failure or the expected Type
  Either<Failure, Type> call(Params params);
}

/// Synchronous use case that doesn't require parameters
/// For sync operations without input parameters
abstract class SyncUseCaseNoParams<Type> {
  /// Execute the synchronous use case without parameters
  /// Returns Either a Failure or the expected Type
  Either<Failure, Type> call();
}

/// Stream-based use case interface
/// For operations that return a stream of data
abstract class StreamUseCase<Type, Params> {
  /// Execute the stream use case with the given parameters
  /// Returns a stream of Either Failure or Type
  Stream<Either<Failure, Type>> call(Params params);
}

/// Stream use case that doesn't require parameters
/// For stream operations without input parameters
abstract class StreamUseCaseNoParams<Type> {
  /// Execute the stream use case without parameters
  /// Returns a stream of Either Failure or Type
  Stream<Either<Failure, Type>> call();
}

/// No parameters class for use cases that don't need input
/// Provides a consistent way to handle parameterless use cases
class NoParams {
  const NoParams();
  
  @override
  bool operator ==(Object other) => other is NoParams;
  
  @override
  int get hashCode => 0;
  
  @override
  String toString() => 'NoParams()';
}

/// Base class for use case parameters
/// Provides equality comparison for parameters
abstract class UseCaseParams {
  const UseCaseParams();
  
  @override
  bool operator ==(Object other);
  
  @override
  int get hashCode;
  
  @override
  String toString();
}