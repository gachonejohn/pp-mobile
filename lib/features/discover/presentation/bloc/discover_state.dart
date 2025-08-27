// lib/features/discover/presentation/bloc/discover_state.dart
import 'package:equatable/equatable.dart';
import '../../../profile/domain/entities/account.dart';

abstract class DiscoverState extends Equatable {
  const DiscoverState();

  @override
  List<Object?> get props => [];
}

class DiscoverInitial extends DiscoverState {}

class DiscoverLoading extends DiscoverState {}

class DiscoverSearchLoading extends DiscoverState {}

class UsersLoaded extends DiscoverState {
  final List<Account> users;
  final String? searchQuery;

  const UsersLoaded({
    required this.users,
    this.searchQuery,
  });

  @override
  List<Object?> get props => [users, searchQuery];
}

class FeaturedUsersLoaded extends DiscoverState {
  final List<Account> featuredUsers;

  const FeaturedUsersLoaded({required this.featuredUsers});

  @override
  List<Object> get props => [featuredUsers];
}

class RecommendedUsersLoaded extends DiscoverState {
  final List<Account> recommendedUsers;

  const RecommendedUsersLoaded({required this.recommendedUsers});

  @override
  List<Object> get props => [recommendedUsers];
}

class DiscoverError extends DiscoverState {
  final String message;

  const DiscoverError({required this.message});

  @override
  List<Object> get props => [message];
}
