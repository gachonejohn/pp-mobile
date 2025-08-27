// lib/features/discover/presentation/bloc/discover_bloc.dart - COMPLETE FIXED VERSION
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import '../../domain/repositories/discover_repository.dart';
import '../../../profile/domain/usecases/search_users.dart';
import 'discover_event.dart';
import 'discover_state.dart';

class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  final DiscoverRepository discoverRepository;
  final SearchUsers searchUsers;
  Timer? _debounce;

  DiscoverBloc({
    required this.discoverRepository,
    required this.searchUsers,
  }) : super(DiscoverInitial()) {
    on<SearchUsersEvent>(_onSearchUsers);
    on<GetFeaturedUsersEvent>(_onGetFeaturedUsers);
    on<GetRecommendedUsersEvent>(_onGetRecommendedUsers);
    on<ClearSearchEvent>(_onClearSearch);
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }

  Future<void> _onSearchUsers(
    SearchUsersEvent event,
    Emitter<DiscoverState> emit,
  ) async {
    // Cancel previous debounce timer
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // FIXED: Validate query before any processing
    final trimmedQuery = event.query.trim();
    
    print('[DiscoverBloc] Search event received: "$trimmedQuery"');
    
    // CRITICAL FIX: Don't process empty or very short queries
    if (trimmedQuery.isEmpty) {
      print('[DiscoverBloc] Empty query - loading featured users instead');
      add(GetFeaturedUsersEvent());
      return;
    }
    
    if (trimmedQuery.length < 2) {
      print('[DiscoverBloc] Query too short (${trimmedQuery.length}) - ignoring');
      return;
    }

    print('[DiscoverBloc] Setting up debounce for query: "$trimmedQuery"');

    // FIXED: Use proper async handling with completer to avoid emit after completion
    final completer = Completer<void>();
    
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        // Double-check query is still valid after debounce
        if (trimmedQuery.isEmpty || trimmedQuery.length < 2) {
          print('[DiscoverBloc] Query became invalid during debounce - aborting');
          if (!completer.isCompleted) completer.complete();
          return;
        }

        // Check if emit is still available (BLoC not closed)
        if (emit.isDone) {
          print('[DiscoverBloc] Emitter is done - aborting search');
          if (!completer.isCompleted) completer.complete();
          return;
        }

        print('[DiscoverBloc] Executing search for: "$trimmedQuery"');
        
        // Only emit if still valid
        if (!emit.isDone) {
          emit(DiscoverSearchLoading());
        }

        final result = await searchUsers(SearchUsersParams(query: trimmedQuery));

        // Check again if emit is still available before emitting result
        if (!emit.isDone) {
          result.fold(
            (failure) {
              print('[DiscoverBloc] Search failed: ${failure.message}');
              emit(DiscoverError(message: failure.message));
            },
            (users) {
              print('[DiscoverBloc] Search successful: ${users.length} users found');
              emit(UsersLoaded(
                users: users,
                searchQuery: trimmedQuery,
              ));
            },
          );
        } else {
          print('[DiscoverBloc] Emitter became done during search execution');
        }
        
        if (!completer.isCompleted) completer.complete();
      } catch (e) {
        print('[DiscoverBloc] Error in debounced search: $e');
        if (!emit.isDone) {
          emit(DiscoverError(message: 'Search failed. Please try again.'));
        }
        if (!completer.isCompleted) completer.complete();
      }
    });
    
    // Wait for the debounced operation to complete (prevents emit after completion)
    try {
      await completer.future.timeout(
        const Duration(seconds: 10), // Add timeout to prevent hanging
        onTimeout: () {
          print('[DiscoverBloc] Search operation timed out');
        },
      );
    } catch (e) {
      print('[DiscoverBloc] Error waiting for search completion: $e');
    }
  }

  Future<void> _onGetFeaturedUsers(
    GetFeaturedUsersEvent event,
    Emitter<DiscoverState> emit,
  ) async {
    print('[DiscoverBloc] Loading featured users');
    
    // Only emit if not already done
    if (!emit.isDone) {
      emit(DiscoverLoading());
    } else {
      print('[DiscoverBloc] Cannot emit DiscoverLoading - emitter is done');
      return;
    }

    try {
      final result = await discoverRepository.getFeaturedUsers();

      // Check if emit is still available before emitting result
      if (!emit.isDone) {
        result.fold(
          (failure) {
            print('[DiscoverBloc] Featured users failed: ${failure.message}');
            emit(DiscoverError(message: failure.message));
          },
          (users) {
            print('[DiscoverBloc] Featured users loaded: ${users.length} users');
            emit(FeaturedUsersLoaded(featuredUsers: users));
          },
        );
      } else {
        print('[DiscoverBloc] Cannot emit featured users result - emitter is done');
      }
    } catch (e) {
      print('[DiscoverBloc] Exception in getFeaturedUsers: $e');
      if (!emit.isDone) {
        emit(DiscoverError(message: 'Failed to load users. Please try again.'));
      }
    }
  }

  Future<void> _onGetRecommendedUsers(
    GetRecommendedUsersEvent event,
    Emitter<DiscoverState> emit,
  ) async {
    print('[DiscoverBloc] Loading recommended users');
    
    if (!emit.isDone) {
      emit(DiscoverLoading());
    } else {
      print('[DiscoverBloc] Cannot emit DiscoverLoading - emitter is done');
      return;
    }

    try {
      final result = await discoverRepository.getRecommendedUsers();

      if (!emit.isDone) {
        result.fold(
          (failure) {
            print('[DiscoverBloc] Recommended users failed: ${failure.message}');
            emit(DiscoverError(message: failure.message));
          },
          (users) {
            print('[DiscoverBloc] Recommended users loaded: ${users.length} users');
            emit(RecommendedUsersLoaded(recommendedUsers: users));
          },
        );
      } else {
        print('[DiscoverBloc] Cannot emit recommended users result - emitter is done');
      }
    } catch (e) {
      print('[DiscoverBloc] Exception in getRecommendedUsers: $e');
      if (!emit.isDone) {
        emit(DiscoverError(message: 'Failed to load recommended users. Please try again.'));
      }
    }
  }

  Future<void> _onClearSearch(
    ClearSearchEvent event,
    Emitter<DiscoverState> emit,
  ) async {
    print('[DiscoverBloc] Clearing search');
    
    // Cancel any pending debounce
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      print('[DiscoverBloc] Cancelled pending debounce timer');
    }
    
    // Load featured users to reset the view
    if (!emit.isDone) {
      add(GetFeaturedUsersEvent());
    } else {
      print('[DiscoverBloc] Cannot add GetFeaturedUsersEvent - emitter is done');
    }
  }
}