// lib/features/profile/presentation/bloc/follow_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/follow.dart';
import '../../domain/usecases/follow_user.dart';
import '../../domain/usecases/unfollow_user.dart';
import '../../domain/usecases/get_followers.dart';
import '../../domain/usecases/get_following.dart';
import '../../domain/usecases/check_follow_status.dart';

// Events
abstract class FollowEvent extends Equatable {
  const FollowEvent();

  @override
  List<Object?> get props => [];
}

class FollowUserEvent extends FollowEvent {
  final String accId;

  const FollowUserEvent({required this.accId});

  @override
  List<Object> get props => [accId];
}

class UnfollowUserEvent extends FollowEvent {
  final String accId;

  const UnfollowUserEvent({required this.accId});

  @override
  List<Object> get props => [accId];
}

class CheckFollowStatusEvent extends FollowEvent {
  final String accId;

  const CheckFollowStatusEvent({required this.accId});

  @override
  List<Object> get props => [accId];
}

class GetFollowersEvent extends FollowEvent {
  final String? accId;

  const GetFollowersEvent({this.accId});

  @override
  List<Object?> get props => [accId];
}

class GetFollowingEvent extends FollowEvent {
  final String? accId;

  const GetFollowingEvent({this.accId});

  @override
  List<Object?> get props => [accId];
}

// States
abstract class FollowState extends Equatable {
  const FollowState();

  @override
  List<Object?> get props => [];
}

class FollowInitial extends FollowState {}

class FollowLoading extends FollowState {}

class FollowActionLoading extends FollowState {}

class FollowStatusLoaded extends FollowState {
  final bool isFollowing;

  const FollowStatusLoaded({required this.isFollowing});

  @override
  List<Object> get props => [isFollowing];
}

class FollowActionSuccess extends FollowState {
  final String message;
  final bool isFollowing;

  const FollowActionSuccess({
    required this.message,
    required this.isFollowing,
  });

  @override
  List<Object> get props => [message, isFollowing];
}

class FollowersLoaded extends FollowState {
  final List<Follow> followers;

  const FollowersLoaded({required this.followers});

  @override
  List<Object> get props => [followers];
}

class FollowingLoaded extends FollowState {
  final List<Follow> following;

  const FollowingLoaded({required this.following});

  @override
  List<Object> get props => [following];
}

class FollowError extends FollowState {
  final String message;

  const FollowError({required this.message});

  @override
  List<Object> get props => [message];
}

// BLoC
class FollowBloc extends Bloc<FollowEvent, FollowState> {
  final FollowUser followUser;
  final UnfollowUser unfollowUser;
  final GetFollowers getFollowers;
  final GetFollowing getFollowing;
  final CheckFollowStatus checkFollowStatus;

  FollowBloc({
    required this.followUser,
    required this.unfollowUser,
    required this.getFollowers,
    required this.getFollowing,
    required this.checkFollowStatus,
  }) : super(FollowInitial()) {
    on<FollowUserEvent>(_onFollowUser);
    on<UnfollowUserEvent>(_onUnfollowUser);
    on<CheckFollowStatusEvent>(_onCheckFollowStatus);
    on<GetFollowersEvent>(_onGetFollowers);
    on<GetFollowingEvent>(_onGetFollowing);
  }

  Future<void> _onCheckFollowStatus(
    CheckFollowStatusEvent event,
    Emitter<FollowState> emit,
  ) async {
    print('[FollowBloc] Checking follow status for: ${event.accId}');
    
    final result = await checkFollowStatus(
      CheckFollowStatusParams(accId: event.accId),
    );

    result.fold(
      (failure) {
        print('[FollowBloc] Error checking follow status: ${failure.message}');
        emit(FollowError(message: failure.message));
      },
      (isFollowing) {
        print('[FollowBloc] Follow status result: $isFollowing');
        emit(FollowStatusLoaded(isFollowing: isFollowing));
      },
    );
  }

  Future<void> _onFollowUser(
    FollowUserEvent event,
    Emitter<FollowState> emit,
  ) async {
    print('[FollowBloc] Following user: ${event.accId}');
    emit(FollowActionLoading());

    final result = await followUser(FollowUserParams(accId: event.accId));

    result.fold(
      (failure) {
        print('[FollowBloc] Follow user error: ${failure.message}');
        emit(FollowError(message: failure.message));
      },
      (response) {
        print('[FollowBloc] Follow user response: $response');
        
        // Always emit success with isFollowing: true for any successful response
        if (response.toLowerCase().contains('already following')) {
          print('[FollowBloc] User already following - emitting success state');
          emit(const FollowActionSuccess(
            message: 'Already following this user',
            isFollowing: true,
          ));
        } else {
          print('[FollowBloc] Successfully followed user - emitting success state');
          emit(const FollowActionSuccess(
            message: 'Successfully followed user',
            isFollowing: true,
          ));
        }
      },
    );
  }

  Future<void> _onUnfollowUser(
    UnfollowUserEvent event,
    Emitter<FollowState> emit,
  ) async {
    print('[FollowBloc] Unfollowing user: ${event.accId}');
    emit(FollowActionLoading());

    final result = await unfollowUser(UnfollowUserParams(accId: event.accId));

    result.fold(
      (failure) {
        print('[FollowBloc] Unfollow user error: ${failure.message}');
        
        // SPECIAL HANDLING: If the error is "not following", treat as success
        if (failure.message.toLowerCase().contains('not following') || 
            failure.message.toLowerCase().contains('400')) {
          print('[FollowBloc] User was not following - treating as unfollow success');
          emit(const FollowActionSuccess(
            message: 'Successfully unfollowed user',
            isFollowing: false,
          ));
        } else {
          emit(FollowError(message: failure.message));
        }
      },
      (response) {
        print('[FollowBloc] Unfollow user response: $response');
        
        // Always emit success with isFollowing: false for successful unfollow
        emit(const FollowActionSuccess(
          message: 'Successfully unfollowed user',
          isFollowing: false,
        ));
      },
    );
  }

  Future<void> _onGetFollowers(
    GetFollowersEvent event,
    Emitter<FollowState> emit,
  ) async {
    emit(FollowLoading());

    final result = await getFollowers(GetFollowersParams(accId: event.accId));

    result.fold(
      (failure) => emit(FollowError(message: failure.message)),
      (followers) => emit(FollowersLoaded(followers: followers)),
    );
  }

  Future<void> _onGetFollowing(
    GetFollowingEvent event,
    Emitter<FollowState> emit,
  ) async {
    emit(FollowLoading());

    final result = await getFollowing(GetFollowingParams(accId: event.accId));

    result.fold(
      (failure) => emit(FollowError(message: failure.message)),
      (following) => emit(FollowingLoaded(following: following)),
    );
  }
}