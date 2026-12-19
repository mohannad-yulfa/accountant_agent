import '../../../../core/local_db/local_database_service.dart';
import '../../domain/entities/field_sales_entities.dart';
import '../../domain/repositories/field_sales_repository.dart';
import '../datasources/field_sales_local_datasource.dart';
import '../datasources/field_sales_remote_datasource.dart';
import '../models/field_sales_models.dart';

class FieldSalesRepositoryImpl implements FieldSalesRepository {
  final FieldSalesRemoteDataSource _remote;
  final FieldSalesLocalDataSource _local;
  final LocalDatabaseService _localDb;

  FieldSalesRepositoryImpl(this._remote, this._local, this._localDb);

  @override
  Future<List<SalesOrderEntity>> loadLocalOrders() async =>
      List<SalesOrderEntity>.from(await _local.listOrders(_localDb.currentSource));

  @override
  Future<List<SalesOrderEntity>> loadOrders({String? repName}) async {
    final src = _localDb.currentSource;
    final localList = await _local.listOrders(src);
    final byId = <String, SalesOrderModel>{
      for (final o in localList) o.id: o,
    };

    try {
      final remoteList = await _remote.listOrders(repName: repName);
      await _localDb.markOnline(sourceKey: src);
      for (final r in remoteList) {
        final existing = byId[r.id];
        if (existing != null && existing.syncState != 'SYNCED') continue;
        final merged = SalesOrderModel(
          id: r.id,
          sourceKey: src,
          orderNumber: r.orderNumber,
          customerGuid: r.customerGuid,
          customerNumber: r.customerNumber,
          customerName: r.customerName,
          customerPhone: r.customerPhone,
          repName: r.repName,
          paymentMethod: r.paymentMethod,
          currencyCode: r.currencyCode,
          notes: r.notes,
          status: r.status,
          syncState: 'SYNCED',
          accountantNotes: r.accountantNotes,
          createdAtUtc: r.createdAtUtc,
          updatedAtUtc: r.updatedAtUtc,
          reviewedAtUtc: r.reviewedAtUtc,
          items: r.items.isNotEmpty ? r.items : (existing?.items ?? const []),
          summaryTotalItems: r.summaryTotalItems,
          summarySubtotal: r.summarySubtotal,
          summaryTotalDiscount: r.summaryTotalDiscount,
          summaryNetTotal: r.summaryNetTotal,
        );
        byId[merged.id] = merged;
        await _local.saveOrder(src, merged);
      }
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
    }

    var result = byId.values.toList();
    if (repName != null && repName.trim().isNotEmpty) {
      final rLower = repName.trim().toLowerCase();
      result = result
          .where((o) => o.repName.trim().toLowerCase() == rLower)
          .toList();
    }
    result.sort((a, b) => b.updatedAtUtc.compareTo(a.updatedAtUtc));
    return List<SalesOrderEntity>.from(result);
  }

  @override
  Future<SalesOrderEntity?> getOrderDetail(String id) async {
    final src = _localDb.currentSource;
    final local = await _local.getOrder(src, id);
    if (local != null && local.syncState != 'SYNCED') return local;

    try {
      final remote = await _remote.getOrderById(id);
      await _local.saveOrder(src, remote);
      await _localDb.markOnline(sourceKey: src);
      return remote;
    } catch (_) {
      return local;
    }
  }

  @override
  Future<void> saveOrderDraft(SalesOrderEntity order) async {
    final src = _localDb.currentSource;
    await _local.saveOrder(src, SalesOrderModel.fromEntity(order));
  }

  @override
  Future<SalesOrderEntity> submitOrder(SalesOrderEntity order) async {
    final src = _localDb.currentSource;
    final pending = SalesOrderModel.fromEntity(
      order.copyWith(
        status: 'PENDING',
        syncState: 'PENDING_SYNC',
        updatedAtUtc: DateTime.now().toUtc().toIso8601String(),
      ),
    );
    await _local.saveOrder(src, pending);

    try {
      final synced = await _remote.submitOrder(pending);
      await _local.saveOrder(src, synced);
      await _localDb.markOnline(sourceKey: src);
      return synced;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      return pending;
    }
  }

  @override
  Future<void> deleteOrder(SalesOrderEntity order) async {
    final src = _localDb.currentSource;
    if (order.isSynced) {
      try {
        await _remote.deleteOrder(order.id);
      } catch (_) {}
    }
    await _local.deleteOrder(src, order.id);
  }

  @override
  Future<List<CashReceiptEntity>> loadLocalReceipts() async =>
      List<CashReceiptEntity>.from(await _local.listReceipts(_localDb.currentSource));

  @override
  Future<List<CashReceiptEntity>> loadReceipts({String? repName}) async {
    final src = _localDb.currentSource;
    final localList = await _local.listReceipts(src);
    final byId = <String, CashReceiptModel>{
      for (final r in localList) r.id: r,
    };

    try {
      final remoteList = await _remote.listReceipts(repName: repName);
      await _localDb.markOnline(sourceKey: src);
      for (final r in remoteList) {
        final existing = byId[r.id];
        if (existing != null && existing.syncState != 'SYNCED') continue;
        byId[r.id] = r;
        await _local.saveReceipt(src, r);
      }
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
    }

    var result = byId.values.toList();
    if (repName != null && repName.trim().isNotEmpty) {
      final rLower = repName.trim().toLowerCase();
      result = result
          .where((r) => r.repName.trim().toLowerCase() == rLower)
          .toList();
    }
    result.sort((a, b) => b.updatedAtUtc.compareTo(a.updatedAtUtc));
    return List<CashReceiptEntity>.from(result);
  }

  @override
  Future<CashReceiptEntity> submitReceipt(CashReceiptEntity receipt) async {
    final src = _localDb.currentSource;
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final pending = CashReceiptModel(
      id: receipt.id,
      sourceKey: src,
      receiptNumber: receipt.receiptNumber,
      customerGuid: receipt.customerGuid,
      customerNumber: receipt.customerNumber,
      customerName: receipt.customerName,
      customerPhone: receipt.customerPhone,
      repName: receipt.repName,
      amount: receipt.amount,
      currencyCode: receipt.currencyCode,
      paymentMethod: receipt.paymentMethod,
      referenceNo: receipt.referenceNo,
      notes: receipt.notes,
      status: 'PENDING',
      syncState: 'PENDING_SYNC',
      accountantNotes: '',
      createdAtUtc: receipt.createdAtUtc,
      updatedAtUtc: nowIso,
    );
    await _local.saveReceipt(src, pending);

    try {
      final synced = await _remote.submitReceipt(pending);
      await _local.saveReceipt(src, synced);
      await _localDb.markOnline(sourceKey: src);
      return synced;
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      return pending;
    }
  }

  @override
  Future<void> deleteReceipt(CashReceiptEntity receipt) async {
    final src = _localDb.currentSource;
    if (receipt.isSynced) {
      try {
        await _remote.deleteReceipt(receipt.id);
      } catch (_) {}
    }
    await _local.deleteReceipt(src, receipt.id);
  }

  @override
  Future<List<RepCustodySummaryEntity>> loadCustody({String? repName}) async {
    final src = _localDb.currentSource;
    try {
      final remote = await _remote.getCustody(repName: repName);
      if (repName == null || repName.isEmpty) {
        await _local.saveCustody(src, remote);
      }
      await _localDb.markOnline(sourceKey: src);
      return List<RepCustodySummaryEntity>.from(remote);
    } catch (_) {
      await _localDb.markOffline(sourceKey: src);
      return List<RepCustodySummaryEntity>.from(await _local.getCustody(src));
    }
  }

  @override
  Future<int> syncPendingQueue() async {
    final src = _localDb.currentSource;
    int syncedCount = 0;

    final pendingOrders = (await _local.listOrders(src))
        .where((o) => o.syncState == 'PENDING_SYNC')
        .toList();
    for (final o in pendingOrders) {
      try {
        final synced = await _remote.submitOrder(o);
        await _local.saveOrder(src, synced);
        syncedCount++;
      } catch (_) {
        await _localDb.markOffline(sourceKey: src);
        return syncedCount;
      }
    }

    final pendingReceipts = (await _local.listReceipts(src))
        .where((r) => r.syncState == 'PENDING_SYNC')
        .toList();
    for (final r in pendingReceipts) {
      try {
        final synced = await _remote.submitReceipt(r);
        await _local.saveReceipt(src, synced);
        syncedCount++;
      } catch (_) {
        await _localDb.markOffline(sourceKey: src);
        return syncedCount;
      }
    }

    if (syncedCount > 0) {
      await _localDb.markOnline(sourceKey: src);
    }
    return syncedCount;
  }
}
