import '../entities/radar_entities.dart';

abstract class RadarRepository {
  Future<RadarReportEntity> getRadarReport({
    required double highDiscountPercent,
    required int unpostedHours,
    required int stagnantDebtDays,
    required double minStagnantBalance,
  });

  Future<RadarReportEntity?> getCachedRadarReport();
}
