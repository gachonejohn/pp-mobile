import 'package:equatable/equatable.dart';
import '../../domain/entities/ad_event.dart';

abstract class AdEventState extends Equatable {
  const AdEventState();

  @override
  List<Object?> get props => [];
}

class AdEventInitial extends AdEventState {}

class AdEventLoading extends AdEventState {}

class HomeAdEventsLoaded extends AdEventState {
  final List<AdEvent> events;
  const HomeAdEventsLoaded(this.events);

  @override
  List<Object?> get props => [events];
}

class AllAdEventsLoaded extends AdEventState {
  final List<AdEvent> events;
  const AllAdEventsLoaded(this.events);

  @override
  List<Object?> get props => [events];
}

class AdEventDetailLoaded extends AdEventState {
  final AdEvent event;
  const AdEventDetailLoaded(this.event);

  @override
  List<Object?> get props => [event];
}

class AdEventEmpty extends AdEventState {}

class AdEventError extends AdEventState {
  final String message;
  const AdEventError(this.message);

  @override
  List<Object?> get props => [message];
}