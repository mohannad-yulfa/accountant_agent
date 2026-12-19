import '../../../../core/local_db/local_database_service.dart';
import '../models/stocktake_models.dart';

abstract class StocktakeLocalDataSource {
  Future<List<StocktakeSessionModel>> listSessions(String sourceKey);
  Future<StocktakeSessionModel?> getSession(String sourceKey, String id);
  Future<void> saveSession(String sourceKey, StocktakeSessionModel session);
  Future<void> deleteSession(String sourceKey, String id);
}

class StocktakeLocalDataSourceImpl implements StocktakeLocalDataSource {
  static const String _tableName = 'stocktake_sessions';

  final LocalDatabaseService _localDb;

  StocktakeLocalDataSourceImpl(this._localDb);

  @override
  Future<List<StocktakeSessionModel>> listSessions(String sourceKey) async {
    final map = _localDb.getTableMap(sourceKey, _tableName);
    final list = map.values
        .whereType<Map>()
        .map((e) => StocktakeSessionModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    list.sort((a, b) => b.updatedAtUtc.compareTo(a.updatedAtUtc));
    return list;
  }

  @override
  Future<StocktakeSessionModel?> getSession(String sourceKey, String id) async {
    final raw = _localDb.getTableMap(sourceKey, _tableName)[id];
    if (raw is Map) {
      return StocktakeSessionModel.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }

  @override
  Future<void> saveSession(
    String sourceKey,
    StocktakeSessionModel session,
  ) async {
    final map = _localDb.getTableMap(sourceKey, _tableName);
    map[session.id] = session.toStorageJson();
    await _localDb.commit();
  }

  @override
  Future<void> deleteSession(String sourceKey, String id) async {
    final map = _localDb.getTableMap(sourceKey, _tableName);
    map.remove(id);
    await _localDb.commit();
  }
}
