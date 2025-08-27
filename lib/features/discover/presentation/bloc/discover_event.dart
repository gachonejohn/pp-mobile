// lib/features/discover/presentation/bloc/discover_event.dart
import 'package:equatable/equatable.dart';

abstract class DiscoverEvent extends Equatable {
  const DiscoverEvent();

  @override
  List<Object?> get props => [];
}

class SearchUsersEvent extends DiscoverEvent {
  final String query;

  const SearchUsersEvent({required this.query});

  @override
  List<Object> get props => [query];
}

class GetFeaturedUsersEvent extends DiscoverEvent {}

class GetRecommendedUsersEvent extends DiscoverEvent {}

class ClearSearchEvent extends DiscoverEvent {}
