import '../../../../core/local_db/local_database_service.dart';
import '../models/invoice_models.dart';

abstract class InvoicesLocalDataSource {
  Future<void> replaceAll(String sourceKey, List<InvoiceSummaryModel> items);
  Future<bool> hasCachedList(String sourceKey);
  Future<List<InvoiceSummaryModel>> queryRecent({
    required String sourceKey,
    int limit = 30,
  });

  Future<void> replaceItems(
    String sourceKey,
    String invoiceGuid,
    List<InvoiceItemModel> items,
  );
  Future<List<InvoiceItemModel>?> getItems(
    String sourceKey,
    String invoiceGuid,
  );
}

class InvoicesLocalDataSourceImpl implements InvoicesLocalDataSource {
  static const String _listMarkerKey = 'invoices_list_synced';

  final LocalDatabaseService _localDb;

  InvoicesLocalDataSourceImpl(this._localDb);

  String _itemsMarkerKey(String guid) => 'inv_items_$guid';

  @override
  Future<void> replaceAll(
    String sourceKey,
    List<InvoiceSummaryModel> items,
  ) async {
    _localDb.setTableList(
      sourceKey,
      'invoices',
      items
          .map((inv) => {
                'guid': inv.guid,
                'invoiceNumber': inv.invoiceNumber,
                'invoiceType': inv.invoiceType,
                'customerName': inv.customerName,
                'invoiceDate': inv.invoiceDate,
                'netTotal': inv.netTotal,
                'totalDiscount': inv.totalDiscount,
                'profits': inv.profits,
                'paymentMethod': inv.paymentMethod,
                'currencyCode': inv.currencyCode,
                'isPosted': inv.isPosted,
              })
          .toList(),
    );
    await _localDb.putSnapshot(sourceKey, _listMarkerKey, {'count': items.length});
    await _localDb.refreshStats(sourceKey);
  }

  @override
  Future<bool> hasCachedList(String sourceKey) async {
    if (await _localDb.hasSnapshot(sourceKey, _listMarkerKey)) return true;
    return _localDb.getTableList(sourceKey, 'invoices').isNotEmpty;
  }

  @override
  Future<List<InvoiceSummaryModel>> queryRecent({
    required String sourceKey,
    int limit = 30,
  }) async {
    final raw = _localDb.getTableList(sourceKey, 'invoices');
    return raw
        .whereType<Map>()
        .take(limit)
        .map((e) => InvoiceSummaryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<void> replaceItems(
    String sourceKey,
    String invoiceGuid,
    List<InvoiceItemModel> items,
  ) async {
    final allItems = _localDb.getTableMap(sourceKey, 'invoice_items');
    allItems[invoiceGuid] = items
        .map((item) => {
              'lineGuid': item.lineGuid,
              'materialCode': item.materialCode,
              'materialName': item.materialName,
              'unit': item.unit,
              'storeName': item.storeName,
              'qty': item.qty,
              'unitPrice': item.unitPrice,
              'discount': item.discount,
              'extra': item.extra,
              'vat': item.vat,
              'profits': item.profits,
              'lineTotal': item.lineTotal,
            })
        .toList();
    await _localDb.putSnapshot(
      sourceKey,
      _itemsMarkerKey(invoiceGuid),
      {'count': items.length},
    );
  }

  @override
  Future<List<InvoiceItemModel>?> getItems(
    String sourceKey,
    String invoiceGuid,
  ) async {
    final hasCached = await _localDb.hasSnapshot(
      sourceKey,
      _itemsMarkerKey(invoiceGuid),
    );
    final raw = _localDb.getTableMap(sourceKey, 'invoice_items')[invoiceGuid];
    if (!hasCached && raw == null) return null;
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => InvoiceItemModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
