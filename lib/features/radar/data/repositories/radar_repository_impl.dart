import '../../../../core/local_db/local_database_service.dart';
import '../../domain/entities/radar_entities.dart';
import '../../domain/repositories/radar_repository.dart';
import '../datasources/radar_local_datasource.dart';
import '../datasources/radar_remote_datasource.dart';

class RadarRepositoryImpl implements RadarRepository {
  final RadarRemoteDataSource _remoteDataSource;
  final RadarLocalDataSource _localDataSource;
  final LocalDatabaseService _localDb;

  RadarRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._localDb,
  );

  @override
  Future<RadarReportEntity> getRadarReport({
    required double highDiscountPercent,
    required int unpostedHours,
    required int stagnantDebtDays,
    required double minStagnantBalance,
  }) async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remoteDataSource.getRadarReport(
        highDiscountPercent: highDiscountPercent,
        unpostedHours: unpostedHours,
        stagnantDebtDays: stagnantDebtDays,
        minStagnantBalance: minStagnantBalance,
      );
      await _localDataSource.saveReport(src, remote);
      await _localDb.markOnline(sourceKey: src);
      return remote;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      final cached = await _localDataSource.getReport(src);
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Future<RadarReportEntity?> getCachedRadarReport() =>
      _localDataSource.getReport(_localDb.currentSource);
}
