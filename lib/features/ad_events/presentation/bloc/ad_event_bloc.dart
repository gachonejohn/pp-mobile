import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/ad_events/repositories/ad_event_repository.dart';
import 'ad_event_event.dart';
import 'ad_event_state.dart';

class AdEventBloc extends Bloc<AdEventEvent, AdEventState> {
  final AdEventRepository repository;

  AdEventBloc(this.repository) : super(AdEventInitial()) {
    on<FetchHomeAdEvents>(_onFetchHomeAdEvents);
    on<FetchAllAdEvents>(_onFetchAllAdEvents);
    on<FetchAdEventDetail>(_onFetchAdEventDetail);
  }

  Future<void> _onFetchHomeAdEvents(
      FetchHomeAdEvents event, Emitter<AdEventState> emit) async {
    emit(AdEventLoading());
    try {
      final data = await repository.getHomeAdEvents();
      if (data.isEmpty) {
        emit(AdEventEmpty());
      } else {
        emit(HomeAdEventsLoaded(data));
      }
    } catch (e) {
      emit(AdEventError('Failed to load ads/events'));
    }
  }

  Future<void> _onFetchAllAdEvents(
      FetchAllAdEvents event, Emitter<AdEventState> emit) async {
    emit(AdEventLoading());
    try {
      final data = await repository.getAllAdEventsForAllPage();
      if (data.isEmpty) {
        emit(AdEventEmpty());
      } else {
        emit(AllAdEventsLoaded(data));
      }
    } catch (e) {
      emit(AdEventError('Failed to load all ads/events'));
    }
  }

  Future<void> _onFetchAdEventDetail(
      FetchAdEventDetail event, Emitter<AdEventState> emit) async {
    emit(AdEventLoading());
    try {
      final detail = await repository.getAdEventDetail(event.adEventId);
      emit(AdEventDetailLoaded(detail));
    } catch (e) {
      emit(AdEventError('Failed to load details'));
    }
  }
}