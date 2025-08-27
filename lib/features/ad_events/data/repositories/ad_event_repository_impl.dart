import 'package:petropal/features/ad_events/repositories/ad_event_repository.dart';

import '../../domain/entities/ad_event.dart';
import '../datasources/ad_event_remote_data_source.dart';
import '../models/ad_event_model.dart';

class AdEventRepositoryImpl implements AdEventRepository {
  final AdEventRemoteDataSource remoteDataSource;

  AdEventRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<AdEvent>> getHomeAdEvents() async {
    List<AdEventModel> list = await remoteDataSource.getActiveAds();
    if (list.isEmpty) {
      list = await remoteDataSource.getAllActiveAdsEvents();
      if (list.isEmpty) {
        list = await remoteDataSource.getAdsOnly();
        if (list.isEmpty) {
          list = await remoteDataSource.getEventsOnly();
        }
      }
    }
    // Map to domain entity
    return list.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<AdEvent>> getAllAdEventsForAllPage() async {
    List<AdEventModel> list = await remoteDataSource.getAllActiveAdsEvents();
    if (list.isEmpty) {
      list = await remoteDataSource.getUpcomingEvents();
      if (list.isEmpty) {
        list = await remoteDataSource.getEventsOnly();
      }
    }
    // Sort by start_date (descending), then created_at if needed
    list.sort((a, b) {
      final aDate = DateTime.tryParse(a.startDate ?? '') ?? DateTime.tryParse(a.createdAt) ?? DateTime(0);
      final bDate = DateTime.tryParse(b.startDate ?? '') ?? DateTime.tryParse(b.createdAt) ?? DateTime(0);
      return bDate.compareTo(aDate);
    });
    // Map to domain entity
    return list.map((e) => e.toEntity()).toList();
  }

  @override
  Future<AdEvent> getAdEventDetail(String id) async {
    final model = await remoteDataSource.getAdEventDetail(id);
    return model.toEntity();
  }
}