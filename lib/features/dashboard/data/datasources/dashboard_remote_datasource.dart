import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/dashboard_models.dart';

abstract class DashboardRemoteDataSource {
  Future<HealthModel> checkHealth();
  Future<DashboardSummaryModel> getSummary();
  Future<DashboardAnalyticsModel> getAnalytics();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final DioClient _client;

  DashboardRemoteDataSourceImpl(this._client);

  @override
  Future<HealthModel> checkHealth() async {
    final data = await _client.get(ApiEndpoints.health);
    return HealthModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  @override
  Future<DashboardSummaryModel> getSummary() async {
    final data = await _client.get(ApiEndpoints.dashboardSummary);
    return DashboardSummaryModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  @override
  Future<DashboardAnalyticsModel> getAnalytics() async {
    final data = await _client.get(ApiEndpoints.dashboardAnalytics);
    return DashboardAnalyticsModel.fromJson(
        Map<String, dynamic>.from(data as Map));
  }
}
