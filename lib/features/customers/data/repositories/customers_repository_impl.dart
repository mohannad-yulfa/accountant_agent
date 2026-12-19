import '../../../../core/local_db/local_database_service.dart';
import '../../domain/entities/customer_entities.dart';
import '../../domain/repositories/customers_repository.dart';
import '../datasources/customers_local_datasource.dart';
import '../datasources/customers_remote_datasource.dart';

class CustomersRepositoryImpl implements CustomersRepository {
  final CustomersRemoteDataSource _remoteDataSource;
  final CustomersLocalDataSource _localDataSource;
  final LocalDatabaseService _localDb;

  CustomersRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._localDb,
  );

  @override
  Future<List<CustomerEntity>> getCustomers({
    String search = '',
    int limit = 100,
  }) async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remoteDataSource.getCustomers(
        search: search,
        limit: limit,
      );
      if (search.trim().isEmpty) {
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
          limit: limit,
        );
      }
      rethrow;
    }
  }

  @override
  Future<List<CustomerEntity>?> getCachedCustomers({
    String search = '',
    int limit = 100,
  }) async {
    final src = _localDb.currentSource;
    if (!await _localDataSource.hasCachedList(src)) return null;
    return _localDataSource.query(
      sourceKey: src,
      search: search,
      limit: limit,
    );
  }

  @override
  Future<List<CustomerStatementLineEntity>> getCustomerStatement(
    String guid, {
    int limit = 50,
  }) async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remoteDataSource.getCustomerStatement(
        guid,
        limit: limit,
      );
      await _localDataSource.replaceStatement(src, guid, remote);
      await _localDb.markOnline(sourceKey: src);
      return remote;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      final cached = await _localDataSource.getStatement(
        src,
        guid,
        limit: limit,
      );
      if (cached != null) return cached;
      rethrow;
    }
  }
}
