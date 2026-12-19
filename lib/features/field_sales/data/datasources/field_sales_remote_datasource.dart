import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/field_sales_models.dart';

abstract class FieldSalesRemoteDataSource {
  Future<List<SalesOrderModel>> listOrders({String? repName, int limit = 100});
  Future<SalesOrderModel> getOrderById(String id);
  Future<SalesOrderModel> submitOrder(SalesOrderModel order);
  Future<void> deleteOrder(String id);

  Future<List<CashReceiptModel>> listReceipts({String? repName, int limit = 100});
  Future<CashReceiptModel> submitReceipt(CashReceiptModel receipt);
  Future<void> deleteReceipt(String id);

  Future<List<RepCustodySummaryModel>> getCustody({String? repName});
}

class FieldSalesRemoteDataSourceImpl implements FieldSalesRemoteDataSource {
  final DioClient _client;

  FieldSalesRemoteDataSourceImpl(this._client);

  @override
  Future<List<SalesOrderModel>> listOrders({
    String? repName,
    int limit = 100,
  }) async {
    final data = await _client.get(
      ApiEndpoints.stagingOrders,
      queryParameters: {
        if (repName != null && repName.isNotEmpty) 'repName': repName,
        'limit': limit,
      },
    );
    return (data as List)
        .whereType<Map>()
        .map(
          (e) => SalesOrderModel.fromJson(
            Map<String, dynamic>.from(e),
            overrideSyncState: 'SYNCED',
          ),
        )
        .toList();
  }

  @override
  Future<SalesOrderModel> getOrderById(String id) async {
    final data = await _client.get(ApiEndpoints.stagingOrderById(id));
    return SalesOrderModel.fromJson(
      Map<String, dynamic>.from(data as Map),
      overrideSyncState: 'SYNCED',
    );
  }

  @override
  Future<SalesOrderModel> submitOrder(SalesOrderModel order) async {
    final data = await _client.post(
      ApiEndpoints.stagingOrders,
      data: order.toSubmitRequestJson(),
    );
    return SalesOrderModel.fromJson(
      Map<String, dynamic>.from(data as Map),
      overrideSyncState: 'SYNCED',
    );
  }

  @override
  Future<void> deleteOrder(String id) async {
    await _client.delete(ApiEndpoints.stagingOrderById(id));
  }

  @override
  Future<List<CashReceiptModel>> listReceipts({
    String? repName,
    int limit = 100,
  }) async {
    final data = await _client.get(
      ApiEndpoints.stagingReceipts,
      queryParameters: {
        if (repName != null && repName.isNotEmpty) 'repName': repName,
        'limit': limit,
      },
    );
    return (data as List)
        .whereType<Map>()
        .map(
          (e) => CashReceiptModel.fromJson(
            Map<String, dynamic>.from(e),
            overrideSyncState: 'SYNCED',
          ),
        )
        .toList();
  }

  @override
  Future<CashReceiptModel> submitReceipt(CashReceiptModel receipt) async {
    final data = await _client.post(
      ApiEndpoints.stagingReceipts,
      data: receipt.toSubmitRequestJson(),
    );
    return CashReceiptModel.fromJson(
      Map<String, dynamic>.from(data as Map),
      overrideSyncState: 'SYNCED',
    );
  }

  @override
  Future<void> deleteReceipt(String id) async {
    await _client.delete(ApiEndpoints.stagingReceiptById(id));
  }

  @override
  Future<List<RepCustodySummaryModel>> getCustody({String? repName}) async {
    final data = await _client.get(
      ApiEndpoints.stagingCustody,
      queryParameters: {
        if (repName != null && repName.isNotEmpty) 'repName': repName,
      },
    );
    return (data as List)
        .whereType<Map>()
        .map((e) => RepCustodySummaryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
