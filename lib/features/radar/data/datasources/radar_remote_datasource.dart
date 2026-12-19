import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/radar_models.dart';

abstract class RadarRemoteDataSource {
  Future<RadarReportModel> getRadarReport({
    required double highDiscountPercent,
    required int unpostedHours,
    required int stagnantDebtDays,
    required double minStagnantBalance,
  });
}

class RadarRemoteDataSourceImpl implements RadarRemoteDataSource {
  final DioClient _client;

  RadarRemoteDataSourceImpl(this._client);

  @override
  Future<RadarReportModel> getRadarReport({
    required double highDiscountPercent,
    required int unpostedHours,
    required int stagnantDebtDays,
    required double minStagnantBalance,
  }) async {
    final data = await _client.get(
      ApiEndpoints.radar,
      queryParameters: {
        'highDiscountPercent': highDiscountPercent,
        'unpostedHours': unpostedHours,
        'stagnantDebtDays': stagnantDebtDays,
        'minStagnantBalance': minStagnantBalance,
      },
    );
    return RadarReportModel.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
