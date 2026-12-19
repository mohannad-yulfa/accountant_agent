import '../entities/field_sales_entities.dart';

abstract class FieldSalesRepository {
  Future<List<SalesOrderEntity>> loadOrders({String? repName});
  Future<List<SalesOrderEntity>> loadLocalOrders();
  Future<SalesOrderEntity?> getOrderDetail(String id);
  Future<void> saveOrderDraft(SalesOrderEntity order);
  Future<SalesOrderEntity> submitOrder(SalesOrderEntity order);
  Future<void> deleteOrder(SalesOrderEntity order);

  Future<List<CashReceiptEntity>> loadReceipts({String? repName});
  Future<List<CashReceiptEntity>> loadLocalReceipts();
  Future<CashReceiptEntity> submitReceipt(CashReceiptEntity receipt);
  Future<void> deleteReceipt(CashReceiptEntity receipt);

  Future<List<RepCustodySummaryEntity>> loadCustody({String? repName});
  Future<int> syncPendingQueue();
}
