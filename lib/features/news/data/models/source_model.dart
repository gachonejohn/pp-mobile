import 'package:petropal/features/news/domain/entities/source.dart';

class SourceModel extends Source {
  const SourceModel({
    required super.sourceId,
    required super.name,
    required super.website,
    required super.logo,
    required super.isVerified,
  });

  factory SourceModel.fromJson(Map<String, dynamic> json) {
    return SourceModel(
      sourceId: json['source_id'],
      name: json['name'],
      website: json['website'],
      logo: json['logo'],
      isVerified: json['is_verified'] ?? false,
    );
  }
}