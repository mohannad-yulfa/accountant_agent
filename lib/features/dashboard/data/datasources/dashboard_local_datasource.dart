import '../../../../core/local_db/local_database_service.dart';
import '../models/dashboard_models.dart';

abstract class DashboardLocalDataSource {
  Future<void> saveHealth(String sourceKey, HealthModel model);
  Future<HealthModel?> getHealth(String sourceKey);

  Future<void> saveSummary(String sourceKey, DashboardSummaryModel model);
  Future<DashboardSummaryModel?> getSummary(String sourceKey);

  Future<void> saveAnalytics(String sourceKey, DashboardAnalyticsModel model);
  Future<DashboardAnalyticsModel?> getAnalytics(String sourceKey);
}

class DashboardLocalDataSourceImpl implements DashboardLocalDataSource {
  final LocalDatabaseService _localDb;

  DashboardLocalDataSourceImpl(this._localDb);

  @override
  Future<void> saveHealth(String sourceKey, HealthModel model) =>
      _localDb.putSnapshot(sourceKey, 'health', model.toJson());

  @override
  Future<HealthModel?> getHealth(String sourceKey) async {
    final json = await _localDb.getSnapshot(sourceKey, 'health');
    return json == null ? null : HealthModel.fromJson(json);
  }

  @override
  Future<void> saveSummary(String sourceKey, DashboardSummaryModel model) =>
      _localDb.putSnapshot(sourceKey, 'dashboard_summary', model.toJson());

  @override
  Future<DashboardSummaryModel?> getSummary(String sourceKey) async {
    final json = await _localDb.getSnapshot(sourceKey, 'dashboard_summary');
    return json == null ? null : DashboardSummaryModel.fromJson(json);
  }

  @override
  Future<void> saveAnalytics(String sourceKey, DashboardAnalyticsModel model) =>
      _localDb.putSnapshot(sourceKey, 'dashboard_analytics', model.toJson());

  @override
  Future<DashboardAnalyticsModel?> getAnalytics(String sourceKey) async {
    final json = await _localDb.getSnapshot(sourceKey, 'dashboard_analytics');
    return json == null ? null : DashboardAnalyticsModel.fromJson(json);
  }
}
