import '../entities/stocktake_entities.dart';

abstract class StocktakeRepository {
  Future<List<StocktakeSessionEntity>> loadSessions();
  Future<List<StocktakeSessionEntity>> loadLocalSessionsOnly();
  Future<StocktakeSessionEntity?> getSessionDetail(String id);
  Future<void> saveDraftLocally(StocktakeSessionEntity session);
  Future<StocktakeSessionEntity> submitSession(StocktakeSessionEntity session);
  Future<int> syncPendingSessions();
  Future<void> deleteSession(StocktakeSessionEntity session);
}
