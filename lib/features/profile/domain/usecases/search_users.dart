// lib/features/profile/domain/usecases/search_users.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/account.dart';
import '../repositories/profile_repository.dart';

class SearchUsers implements UseCase<List<Account>, SearchUsersParams> {
  final ProfileRepository repository;

  SearchUsers(this.repository);

  @override
  Future<Either<Failure, List<Account>>> call(SearchUsersParams params) async {
    return await repository.searchUsers(params.query);
  }
}

class SearchUsersParams extends Equatable {
  final String query;

  const SearchUsersParams({required this.query});

  @override
  List<Object> get props => [query];
}