import '../entities/dashboard_entities.dart';

abstract class DashboardRepository {
  Future<HealthEntity> checkHealth({bool forceRemote = false});
  Future<DashboardSummaryEntity> getSummary();
  Future<DashboardAnalyticsEntity> getAnalytics();

  Future<HealthEntity?> getCachedHealth();
  Future<DashboardSummaryEntity?> getCachedSummary();
  Future<DashboardAnalyticsEntity?> getCachedAnalytics();
}
