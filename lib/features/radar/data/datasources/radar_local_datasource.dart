import '../../../../core/local_db/local_database_service.dart';
import '../models/radar_models.dart';

abstract class RadarLocalDataSource {
  Future<void> saveReport(String sourceKey, RadarReportModel model);
  Future<RadarReportModel?> getReport(String sourceKey);
}

class RadarLocalDataSourceImpl implements RadarLocalDataSource {
  final LocalDatabaseService _localDb;

  RadarLocalDataSourceImpl(this._localDb);

  @override
  Future<void> saveReport(String sourceKey, RadarReportModel model) =>
      _localDb.putSnapshot(sourceKey, 'radar_report', model.toJson());

  @override
  Future<RadarReportModel?> getReport(String sourceKey) async {
    final json = await _localDb.getSnapshot(sourceKey, 'radar_report');
    return json == null ? null : RadarReportModel.fromJson(json);
  }
}
