import '../entities/field_sales_entities.dart';
import '../repositories/field_sales_repository.dart';

class FieldSalesUseCases {
  final FieldSalesRepository _repo;
  FieldSalesUseCases(this._repo);

  Future<List<SalesOrderEntity>> loadOrders({String? repName}) =>
      _repo.loadOrders(repName: repName);
  Future<List<SalesOrderEntity>> loadLocalOrders() => _repo.loadLocalOrders();
  Future<SalesOrderEntity?> getOrderDetail(String id) =>
      _repo.getOrderDetail(id);
  Future<void> saveOrderDraft(SalesOrderEntity order) =>
      _repo.saveOrderDraft(order);
  Future<SalesOrderEntity> submitOrder(SalesOrderEntity order) =>
      _repo.submitOrder(order);
  Future<void> deleteOrder(SalesOrderEntity order) => _repo.deleteOrder(order);

  Future<List<CashReceiptEntity>> loadReceipts({String? repName}) =>
      _repo.loadReceipts(repName: repName);
  Future<List<CashReceiptEntity>> loadLocalReceipts() =>
      _repo.loadLocalReceipts();
  Future<CashReceiptEntity> submitReceipt(CashReceiptEntity receipt) =>
      _repo.submitReceipt(receipt);
  Future<void> deleteReceipt(CashReceiptEntity receipt) =>
      _repo.deleteReceipt(receipt);

  Future<List<RepCustodySummaryEntity>> loadCustody({String? repName}) =>
      _repo.loadCustody(repName: repName);
  Future<int> syncPendingQueue() => _repo.syncPendingQueue();
}
