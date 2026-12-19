import '../entities/stocktake_entities.dart';
import '../repositories/stocktake_repository.dart';

class LoadStocktakesUseCase {
  final StocktakeRepository _repo;
  LoadStocktakesUseCase(this._repo);

  Future<List<StocktakeSessionEntity>> call() => _repo.loadSessions();
  Future<List<StocktakeSessionEntity>> localOnly() =>
      _repo.loadLocalSessionsOnly();
}

class GetStocktakeDetailUseCase {
  final StocktakeRepository _repo;
  GetStocktakeDetailUseCase(this._repo);

  Future<StocktakeSessionEntity?> call(String id) => _repo.getSessionDetail(id);
}

class SaveStocktakeDraftUseCase {
  final StocktakeRepository _repo;
  SaveStocktakeDraftUseCase(this._repo);

  Future<void> call(StocktakeSessionEntity session) =>
      _repo.saveDraftLocally(session);
}

class SubmitStocktakeUseCase {
  final StocktakeRepository _repo;
  SubmitStocktakeUseCase(this._repo);

  Future<StocktakeSessionEntity> call(StocktakeSessionEntity session) =>
      _repo.submitSession(session);
}

class SyncPendingStocktakesUseCase {
  final StocktakeRepository _repo;
  SyncPendingStocktakesUseCase(this._repo);

  Future<int> call() => _repo.syncPendingSessions();
}

class DeleteStocktakeUseCase {
  final StocktakeRepository _repo;
  DeleteStocktakeUseCase(this._repo);

  Future<void> call(StocktakeSessionEntity session) =>
      _repo.deleteSession(session);
}
