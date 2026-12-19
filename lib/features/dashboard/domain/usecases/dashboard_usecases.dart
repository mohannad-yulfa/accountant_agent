import '../entities/dashboard_entities.dart';
import '../repositories/dashboard_repository.dart';

class GetHealthUseCase {
  final DashboardRepository _repo;
  GetHealthUseCase(this._repo);
  Future<HealthEntity> call({bool forceRemote = false}) =>
      _repo.checkHealth(forceRemote: forceRemote);
  Future<HealthEntity?> cached() => _repo.getCachedHealth();
}

class GetDashboardSummaryUseCase {
  final DashboardRepository _repo;
  GetDashboardSummaryUseCase(this._repo);
  Future<DashboardSummaryEntity> call() => _repo.getSummary();
  Future<DashboardSummaryEntity?> cached() => _repo.getCachedSummary();
}

class GetDashboardAnalyticsUseCase {
  final DashboardRepository _repo;
  GetDashboardAnalyticsUseCase(this._repo);
  Future<DashboardAnalyticsEntity> call() => _repo.getAnalytics();
  Future<DashboardAnalyticsEntity?> cached() => _repo.getCachedAnalytics();
}
