import '../../../../core/local_db/local_database_service.dart';
import '../models/field_sales_models.dart';

abstract class FieldSalesLocalDataSource {
  Future<List<SalesOrderModel>> listOrders(String sourceKey);
  Future<SalesOrderModel?> getOrder(String sourceKey, String id);
  Future<void> saveOrder(String sourceKey, SalesOrderModel order);
  Future<void> deleteOrder(String sourceKey, String id);

  Future<List<CashReceiptModel>> listReceipts(String sourceKey);
  Future<void> saveReceipt(String sourceKey, CashReceiptModel receipt);
  Future<void> deleteReceipt(String sourceKey, String id);

  Future<List<RepCustodySummaryModel>> getCustody(String sourceKey);
  Future<void> saveCustody(String sourceKey, List<RepCustodySummaryModel> rows);
}

class FieldSalesLocalDataSourceImpl implements FieldSalesLocalDataSource {
  static const String _ordersTable = 'field_sales_orders';
  static const String _receiptsTable = 'field_cash_receipts';
  static const String _custodyKey = 'field_rep_custody';

  final LocalDatabaseService _localDb;

  FieldSalesLocalDataSourceImpl(this._localDb);

  @override
  Future<List<SalesOrderModel>> listOrders(String sourceKey) async {
    final map = _localDb.getTableMap(sourceKey, _ordersTable);
    final list = map.values
        .whereType<Map>()
        .map((e) => SalesOrderModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    list.sort((a, b) => b.updatedAtUtc.compareTo(a.updatedAtUtc));
    return list;
  }

  @override
  Future<SalesOrderModel?> getOrder(String sourceKey, String id) async {
    final raw = _localDb.getTableMap(sourceKey, _ordersTable)[id];
    if (raw is Map) {
      return SalesOrderModel.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }

  @override
  Future<void> saveOrder(String sourceKey, SalesOrderModel order) async {
    final map = _localDb.getTableMap(sourceKey, _ordersTable);
    map[order.id] = order.toStorageJson();
    await _localDb.commit();
  }

  @override
  Future<void> deleteOrder(String sourceKey, String id) async {
    final map = _localDb.getTableMap(sourceKey, _ordersTable);
    map.remove(id);
    await _localDb.commit();
  }

  @override
  Future<List<CashReceiptModel>> listReceipts(String sourceKey) async {
    final map = _localDb.getTableMap(sourceKey, _receiptsTable);
    final list = map.values
        .whereType<Map>()
        .map((e) => CashReceiptModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    list.sort((a, b) => b.updatedAtUtc.compareTo(a.updatedAtUtc));
    return list;
  }

  @override
  Future<void> saveReceipt(String sourceKey, CashReceiptModel receipt) async {
    final map = _localDb.getTableMap(sourceKey, _receiptsTable);
    map[receipt.id] = receipt.toStorageJson();
    await _localDb.commit();
  }

  @override
  Future<void> deleteReceipt(String sourceKey, String id) async {
    final map = _localDb.getTableMap(sourceKey, _receiptsTable);
    map.remove(id);
    await _localDb.commit();
  }

  @override
  Future<List<RepCustodySummaryModel>> getCustody(String sourceKey) async {
    final snap = await _localDb.getSnapshot(sourceKey, _custodyKey);
    final raw = snap?['rows'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => RepCustodySummaryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<void> saveCustody(
    String sourceKey,
    List<RepCustodySummaryModel> rows,
  ) async {
    await _localDb.putSnapshot(sourceKey, _custodyKey, {
      'rows': rows.map((e) => e.toJson()).toList(),
    });
  }
}
