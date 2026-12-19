import '../entities/sync_entities.dart';
import '../repositories/settings_repository.dart';

class TriggerManualSyncUseCase {
  final SettingsRepository _repo;
  TriggerManualSyncUseCase(this._repo);

  Future<SyncResultEntity> call({String? source}) =>
      _repo.triggerSync(source: source);
}
