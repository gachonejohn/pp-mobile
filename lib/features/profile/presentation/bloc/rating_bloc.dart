// lib/features/profile/presentation/bloc/rating_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/rating.dart';
import '../../domain/usecases/get_ratings.dart';
import '../../domain/usecases/create_rating.dart';

// Events
abstract class RatingEvent extends Equatable {
  const RatingEvent();

  @override
  List<Object?> get props => [];
}

class GetRatingsEvent extends RatingEvent {
  final String? accId;

  const GetRatingsEvent({this.accId});

  @override
  List<Object?> get props => [accId];
}

class CreateRatingEvent extends RatingEvent {
  final String ratedUserId;
  final int ratingCount;
  final String? reviewContent;

  const CreateRatingEvent({
    required this.ratedUserId,
    required this.ratingCount,
    this.reviewContent,
  });

  @override
  List<Object?> get props => [ratedUserId, ratingCount, reviewContent];
}

class ResetRatingEvent extends RatingEvent {}

// States
abstract class RatingState extends Equatable {
  const RatingState();

  @override
  List<Object?> get props => [];
}

class RatingInitial extends RatingState {}

class RatingLoading extends RatingState {}

class RatingsLoaded extends RatingState {
  final List<Rating> ratings;
  final double averageRating;
  final Map<int, int> ratingDistribution;

  const RatingsLoaded({
    required this.ratings,
    required this.averageRating,
    required this.ratingDistribution,
  });

  @override
  List<Object> get props => [ratings, averageRating, ratingDistribution];
}

class RatingCreateLoading extends RatingState {}

class RatingCreateSuccess extends RatingState {
  final Rating rating;

  const RatingCreateSuccess({required this.rating});

  @override
  List<Object> get props => [rating];
}

class RatingError extends RatingState {
  final String message;

  const RatingError({required this.message});

  @override
  List<Object> get props => [message];
}

// BLoC
class RatingBloc extends Bloc<RatingEvent, RatingState> {
  final GetRatings getRatings;
  final CreateRating createRating;

  RatingBloc({
    required this.getRatings,
    required this.createRating,
  }) : super(RatingInitial()) {
    on<GetRatingsEvent>(_onGetRatings);
    on<CreateRatingEvent>(_onCreateRating);
    on<ResetRatingEvent>(_onResetRating);
  }

  Future<void> _onGetRatings(
    GetRatingsEvent event,
    Emitter<RatingState> emit,
  ) async {
    emit(RatingLoading());

    final result = await getRatings(GetRatingsParams(accId: event.accId));

    result.fold(
      (failure) => emit(RatingError(message: failure.message)),
      (ratings) {
        final averageRating = _calculateAverageRating(ratings);
        final distribution = _calculateRatingDistribution(ratings);
        
        emit(RatingsLoaded(
          ratings: ratings,
          averageRating: averageRating,
          ratingDistribution: distribution,
        ));
      },
    );
  }

  Future<void> _onCreateRating(
    CreateRatingEvent event,
    Emitter<RatingState> emit,
  ) async {
    emit(RatingCreateLoading());

    final result = await createRating(
      CreateRatingParams(
        ratedUserId: event.ratedUserId,
        ratingCount: event.ratingCount,
        reviewContent: event.reviewContent,
      ),
    );

    result.fold(
      (failure) => emit(RatingError(message: failure.message)),
      (rating) {
        emit(RatingCreateSuccess(rating: rating));
        
        // Refresh ratings list
        add(GetRatingsEvent(accId: event.ratedUserId));
      },
    );
  }

  Future<void> _onResetRating(
    ResetRatingEvent event,
    Emitter<RatingState> emit,
  ) async {
    emit(RatingInitial());
  }

  double _calculateAverageRating(List<Rating> ratings) {
    if (ratings.isEmpty) return 0.0;
    
    final total = ratings.fold<int>(
      0,
      (sum, rating) => sum + rating.ratingCount,
    );
    
    return total / ratings.length;
  }

  Map<int, int> _calculateRatingDistribution(List<Rating> ratings) {
    final distribution = <int, int>{
      1: 0,
      2: 0,
      3: 0,
      4: 0,
      5: 0,
    };

    for (final rating in ratings) {
      final count = rating.ratingCount;
      if (distribution.containsKey(count)) {
        distribution[count] = distribution[count]! + 1;
      }
    }

    return distribution;
  }
}