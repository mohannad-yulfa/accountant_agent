import '../../../../core/local_db/local_database_service.dart';
import '../../domain/entities/dashboard_entities.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_local_datasource.dart';
import '../datasources/dashboard_remote_datasource.dart';
import '../models/dashboard_models.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;
  final DashboardLocalDataSource _localDataSource;
  final LocalDatabaseService _localDb;

  DashboardRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._localDb,
  );

  @override
  Future<HealthEntity> checkHealth({bool forceRemote = false}) async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remoteDataSource.checkHealth();
      await _localDataSource.saveHealth(src, remote);
      await _localDb.markOnline(
        sourceKey: src,
        databaseName: remote.databaseName,
      );
      return remote;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      if (forceRemote) rethrow;
      final cached = await _localDataSource.getHealth(src);
      if (cached != null) {
        return HealthModel(
          status: 'OFFLINE',
          databaseName: cached.databaseName,
          serverTime: cached.serverTime,
        );
      }
      rethrow;
    }
  }

  @override
  Future<DashboardSummaryEntity> getSummary() async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remoteDataSource.getSummary();
      await _localDataSource.saveSummary(src, remote);
      await _localDb.markOnline(sourceKey: src);
      return remote;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      final cached = await _localDataSource.getSummary(src);
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Future<DashboardAnalyticsEntity> getAnalytics() async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remoteDataSource.getAnalytics();
      await _localDataSource.saveAnalytics(src, remote);
      await _localDb.markOnline(sourceKey: src);
      return remote;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      final cached = await _localDataSource.getAnalytics(src);
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Future<HealthEntity?> getCachedHealth() async {
    final cached = await _localDataSource.getHealth(_localDb.currentSource);
    if (cached == null) return null;
    if (_localDb.isOffline.value) {
      return HealthModel(
        status: 'OFFLINE',
        databaseName: cached.databaseName,
        serverTime: cached.serverTime,
      );
    }
    return cached;
  }

  @override
  Future<DashboardSummaryEntity?> getCachedSummary() =>
      _localDataSource.getSummary(_localDb.currentSource);

  @override
  Future<DashboardAnalyticsEntity?> getCachedAnalytics() =>
      _localDataSource.getAnalytics(_localDb.currentSource);
}
