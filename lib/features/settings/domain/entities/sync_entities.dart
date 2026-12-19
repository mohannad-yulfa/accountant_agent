class SyncResultEntity {
  final String sourceKey;
  final bool succeeded;
  final String timestampUtc;
  final String message;

  const SyncResultEntity({
    required this.sourceKey,
    required this.succeeded,
    required this.timestampUtc,
    required this.message,
  });
}
