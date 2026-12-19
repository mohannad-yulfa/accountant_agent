import '../../domain/entities/sync_entities.dart';

class SyncResultModel extends SyncResultEntity {
  const SyncResultModel({
    required super.sourceKey,
    required super.succeeded,
    required super.timestampUtc,
    required super.message,
  });

  factory SyncResultModel.fromJson(Map<String, dynamic> json) => SyncResultModel(
        sourceKey: json['sourceKey']?.toString() ?? '',
        succeeded: json['succeeded'] == true,
        timestampUtc: json['timestampUtc']?.toString() ?? '',
        message: json['message']?.toString() ?? '',
      );
}
