import 'package:dio/dio.dart';
import '../models/ad_event_model.dart';

abstract class AdEventRemoteDataSource {
  Future<List<AdEventModel>> getActiveAds();
  Future<List<AdEventModel>> getAllActiveAdsEvents();
  Future<List<AdEventModel>> getAdsOnly();
  Future<List<AdEventModel>> getEventsOnly();
  Future<List<AdEventModel>> getUpcomingEvents();
  Future<AdEventModel> getAdEventDetail(String id);
}

class AdEventRemoteDataSourceImpl implements AdEventRemoteDataSource {
  final Dio dio;
  final String baseUrl;
  
  AdEventRemoteDataSourceImpl(this.dio, this.baseUrl);

  @override
  Future<List<AdEventModel>> getActiveAds() async {
    final response = await dio.get('$baseUrl/ads-events/active-ads/');
    return (response.data['results'] as List)
        .map((e) => AdEventModel.fromJson(e)).toList();
  }

  @override
  Future<List<AdEventModel>> getAllActiveAdsEvents() async {
    final response = await dio.get('$baseUrl/ads-events/');
    return (response.data['results'] as List)
        .map((e) => AdEventModel.fromJson(e)).toList();
  }

  @override
  Future<List<AdEventModel>> getAdsOnly() async {
    final response = await dio.get('$baseUrl/ads-events/ads/');
    return (response.data['results'] as List)
        .map((e) => AdEventModel.fromJson(e)).toList();
  }

  @override
  Future<List<AdEventModel>> getEventsOnly() async {
    final response = await dio.get('$baseUrl/ads-events/events/');
    return (response.data['results'] as List)
        .map((e) => AdEventModel.fromJson(e)).toList();
  }

  @override
  Future<List<AdEventModel>> getUpcomingEvents() async {
    final response = await dio.get('$baseUrl/ads-events/upcoming-events/');
    return (response.data['results'] as List)
        .map((e) => AdEventModel.fromJson(e)).toList();
  }

  @override
  Future<AdEventModel> getAdEventDetail(String id) async {
    final response = await dio.get('$baseUrl/ads-events/$id/');
    return AdEventModel.fromJson(response.data);
  }
}