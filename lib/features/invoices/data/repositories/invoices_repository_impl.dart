import '../../../../core/local_db/local_database_service.dart';
import '../../domain/entities/invoice_entities.dart';
import '../../domain/repositories/invoices_repository.dart';
import '../datasources/invoices_local_datasource.dart';
import '../datasources/invoices_remote_datasource.dart';

class InvoicesRepositoryImpl implements InvoicesRepository {
  final InvoicesRemoteDataSource _remoteDataSource;
  final InvoicesLocalDataSource _localDataSource;
  final LocalDatabaseService _localDb;

  InvoicesRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._localDb,
  );

  @override
  Future<List<InvoiceSummaryEntity>> getRecentInvoices({int limit = 30}) async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remoteDataSource.getRecentInvoices(limit: limit);
      await _localDataSource.replaceAll(src, remote);
      await _localDb.markOnline(sourceKey: src);
      return remote;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      if (await _localDataSource.hasCachedList(src)) {
        return _localDataSource.queryRecent(sourceKey: src, limit: limit);
      }
      rethrow;
    }
  }

  @override
  Future<List<InvoiceSummaryEntity>?> getCachedRecentInvoices({
    int limit = 30,
  }) async {
    final src = _localDb.currentSource;
    if (!await _localDataSource.hasCachedList(src)) return null;
    return _localDataSource.queryRecent(sourceKey: src, limit: limit);
  }

  @override
  Future<List<InvoiceItemEntity>> getInvoiceItems(String guid) async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remoteDataSource.getInvoiceItems(guid);
      await _localDataSource.replaceItems(src, guid, remote);
      await _localDb.markOnline(sourceKey: src);
      return remote;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      final cached = await _localDataSource.getItems(src, guid);
      if (cached != null) return cached;
      rethrow;
    }
  }
}
