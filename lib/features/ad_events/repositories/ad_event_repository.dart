
import 'package:petropal/features/ad_events/domain/entities/ad_event.dart';

abstract class AdEventRepository {
  Future<List<AdEvent>> getHomeAdEvents();
  Future<List<AdEvent>> getAllAdEventsForAllPage();
  Future<AdEvent> getAdEventDetail(String id);
}