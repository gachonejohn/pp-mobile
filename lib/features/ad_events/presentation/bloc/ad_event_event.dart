import 'package:equatable/equatable.dart';

abstract class AdEventEvent extends Equatable {
  const AdEventEvent();

  @override
  List<Object?> get props => [];
}

class FetchHomeAdEvents extends AdEventEvent {}

class FetchAllAdEvents extends AdEventEvent {}

class FetchAdEventDetail extends AdEventEvent {
  final String adEventId;
  const FetchAdEventDetail(this.adEventId);

  @override
  List<Object?> get props => [adEventId];
}