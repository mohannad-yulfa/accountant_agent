import '../../../../core/local_db/local_database_service.dart';
import '../../domain/entities/material_entities.dart';
import '../../domain/repositories/materials_repository.dart';
import '../datasources/materials_local_datasource.dart';
import '../datasources/materials_remote_datasource.dart';

class MaterialsRepositoryImpl implements MaterialsRepository {
  final MaterialsRemoteDataSource _remoteDataSource;
  final MaterialsLocalDataSource _localDataSource;
  final LocalDatabaseService _localDb;

  MaterialsRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._localDb,
  );

  @override
  Future<List<MaterialEntity>> getMaterials({
    String search = '',
    bool lowStockOnly = false,
    int limit = 100,
  }) async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remoteDataSource.getMaterials(
        search: search,
        lowStockOnly: lowStockOnly,
        limit: limit,
      );
      if (search.trim().isEmpty && !lowStockOnly) {
        await _localDataSource.replaceAll(src, remote);
      } else if (remote.isNotEmpty) {
        await _localDataSource.upsert(src, remote);
      }
      await _localDb.markOnline(sourceKey: src);
      return remote;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      if (await _localDataSource.hasCachedList(src)) {
        return _localDataSource.query(
          sourceKey: src,
          search: search,
          lowStockOnly: lowStockOnly,
          limit: limit,
        );
      }
      rethrow;
    }
  }

  @override
  Future<List<MaterialEntity>?> getCachedMaterials({
    String search = '',
    bool lowStockOnly = false,
    int limit = 100,
  }) async {
    final src = _localDb.currentSource;
    if (!await _localDataSource.hasCachedList(src)) return null;
    return _localDataSource.query(
      sourceKey: src,
      search: search,
      lowStockOnly: lowStockOnly,
      limit: limit,
    );
  }

  @override
  Future<List<MaterialStoreStockEntity>> getMaterialStoreStock(
    String guid,
  ) async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remoteDataSource.getMaterialStoreStock(guid);
      await _localDataSource.replaceStoreStock(src, guid, remote);
      await _localDb.markOnline(sourceKey: src);
      return remote;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      final cached = await _localDataSource.getStoreStock(src, guid);
      if (cached != null) return cached;
      rethrow;
    }
  }
}
