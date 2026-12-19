import '../entities/radar_entities.dart';
import '../repositories/radar_repository.dart';

class GetRadarReportUseCase {
  final RadarRepository _repo;
  GetRadarReportUseCase(this._repo);

  Future<RadarReportEntity> call({
    required double highDiscountPercent,
    required int unpostedHours,
    required int stagnantDebtDays,
    required double minStagnantBalance,
  }) =>
      _repo.getRadarReport(
        highDiscountPercent: highDiscountPercent,
        unpostedHours: unpostedHours,
        stagnantDebtDays: stagnantDebtDays,
        minStagnantBalance: minStagnantBalance,
      );

  Future<RadarReportEntity?> cached() => _repo.getCachedRadarReport();
}
