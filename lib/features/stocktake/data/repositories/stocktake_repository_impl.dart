import '../../../../core/local_db/local_database_service.dart';
import '../../domain/entities/stocktake_entities.dart';
import '../../domain/repositories/stocktake_repository.dart';
import '../datasources/stocktake_local_datasource.dart';
import '../datasources/stocktake_remote_datasource.dart';
import '../models/stocktake_models.dart';

class StocktakeRepositoryImpl implements StocktakeRepository {
  final StocktakeRemoteDataSource _remote;
  final StocktakeLocalDataSource _local;
  final LocalDatabaseService _localDb;

  StocktakeRepositoryImpl(this._remote, this._local, this._localDb);

  @override
  Future<List<StocktakeSessionEntity>> loadLocalSessionsOnly() async {
    return List<StocktakeSessionEntity>.from(await _local.listSessions(_localDb.currentSource));
  }

  @override
  Future<List<StocktakeSessionEntity>> loadSessions() async {
    final src = _localDb.currentSource;
    final localList = await _local.listSessions(src);
    final byId = <String, StocktakeSessionModel>{
      for (final s in localList) s.id: s,
    };

    try {
      final remoteList = await _remote.listRemoteSessions();
      await _localDb.markOnline(sourceKey: src);

      for (final remote in remoteList) {
        final existing = byId[remote.id];
        if (existing != null && existing.syncState != 'SYNCED') {
          continue;
        }
        final merged = StocktakeSessionModel(
          id: remote.id,
          sourceKey: src,
          title: remote.title,
          warehouseName: remote.warehouseName,
          createdBy: remote.createdBy,
          notes: remote.notes,
          status: remote.status,
          syncState: 'SYNCED',
          accountantNotes: remote.accountantNotes,
          createdAtUtc: remote.createdAtUtc,
          updatedAtUtc: remote.updatedAtUtc,
          reviewedAtUtc: remote.reviewedAtUtc,
          items: remote.items.isNotEmpty
              ? remote.items
              : (existing?.items ?? const []),
          summaryTotalItems: remote.summaryTotalItems,
          summaryDiscrepancyItems: remote.summaryDiscrepancyItems,
          summaryShortageValue: remote.summaryShortageValue,
          summarySurplusValue: remote.summarySurplusValue,
          summaryNetVarianceValue: remote.summaryNetVarianceValue,
        );
        byId[merged.id] = merged;
        await _local.saveSession(src, merged);
      }
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
    }

    final result = byId.values.toList()
      ..sort((a, b) => b.updatedAtUtc.compareTo(a.updatedAtUtc));
    return List<StocktakeSessionEntity>.from(result);
  }

  @override
  Future<StocktakeSessionEntity?> getSessionDetail(String id) async {
    final src = _localDb.currentSource;
    final local = await _local.getSession(src, id);
    if (local != null && local.syncState != 'SYNCED') {
      return local;
    }

    try {
      final remote = await _remote.getRemoteSession(id);
      final normalized = StocktakeSessionModel.fromEntity(
        remote.copyWith(syncState: 'SYNCED'),
      );
      await _local.saveSession(src, normalized);
      await _localDb.markOnline(sourceKey: src);
      return normalized;
    } catch (_) {
      return local;
    }
  }

  @override
  Future<void> saveDraftLocally(StocktakeSessionEntity session) async {
    final src = _localDb.currentSource;
    final model = StocktakeSessionModel.fromEntity(session);
    await _local.saveSession(src, model);
  }

  @override
  Future<StocktakeSessionEntity> submitSession(
    StocktakeSessionEntity session,
  ) async {
    final src = _localDb.currentSource;
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final pendingModel = StocktakeSessionModel.fromEntity(
      session.copyWith(
        status: 'PENDING',
        syncState: 'PENDING_SYNC',
        updatedAtUtc: nowIso,
      ),
    );

    await _local.saveSession(src, pendingModel);

    try {
      final synced = await _remote.submitSession(pendingModel);
      await _local.saveSession(src, synced);
      await _localDb.markOnline(sourceKey: src);
      return synced;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      return pendingModel;
    }
  }

  @override
  Future<int> syncPendingSessions() async {
    final src = _localDb.currentSource;
    final localList = await _local.listSessions(src);
    final pending =
        localList.where((s) => s.syncState == 'PENDING_SYNC').toList();

    int syncedCount = 0;
    for (final s in pending) {
      try {
        final synced = await _remote.submitSession(s);
        await _local.saveSession(src, synced);
        syncedCount++;
      } catch (_) {
        await _localDb.markOffline(sourceKey: src);
        break;
      }
    }

    if (syncedCount > 0) {
      await _localDb.markOnline(sourceKey: src);
    }
    return syncedCount;
  }

  @override
  Future<void> deleteSession(StocktakeSessionEntity session) async {
    final src = _localDb.currentSource;
    if (session.syncState == 'SYNCED') {
      try {
        await _remote.deleteRemoteSession(session.id);
      } catch (_) {}
    }
    await _local.deleteSession(src, session.id);
  }
}
