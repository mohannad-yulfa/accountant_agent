import '../../domain/entities/sync_entities.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_remote_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsRemoteDataSource _remoteDataSource;

  SettingsRepositoryImpl(this._remoteDataSource);

  @override
  Future<SyncResultEntity> triggerSync({String? source}) =>
      _remoteDataSource.triggerSync(source: source);
}
