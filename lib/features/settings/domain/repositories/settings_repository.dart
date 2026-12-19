import '../entities/sync_entities.dart';

abstract class SettingsRepository {
  Future<SyncResultEntity> triggerSync({String? source});
}
