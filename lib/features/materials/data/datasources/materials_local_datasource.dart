import '../../../../core/local_db/local_database_service.dart';
import '../models/material_models.dart';

abstract class MaterialsLocalDataSource {
  Future<void> replaceAll(String sourceKey, List<MaterialModel> items);
  Future<void> upsert(String sourceKey, List<MaterialModel> items);
  Future<bool> hasCachedList(String sourceKey);
  Future<List<MaterialModel>> query({
    required String sourceKey,
    String search = '',
    bool lowStockOnly = false,
    int limit = 100,
  });

  Future<void> replaceStoreStock(
    String sourceKey,
    String materialGuid,
    List<MaterialStoreStockModel> items,
  );
  Future<List<MaterialStoreStockModel>?> getStoreStock(
    String sourceKey,
    String materialGuid,
  );
}

class MaterialsLocalDataSourceImpl implements MaterialsLocalDataSource {
  static const String _listMarkerKey = 'materials_list_synced';

  final LocalDatabaseService _localDb;

  MaterialsLocalDataSourceImpl(this._localDb);

  String _stockMarkerKey(String guid) => 'mat_stock_$guid';

  Map<String, dynamic> _toMap(MaterialModel m) => {
        'guid': m.guid,
        'code': m.code,
        'name': m.name,
        'barCode': m.barCode,
        'groupName': m.groupName,
        'unit': m.unit,
        'stockQty': m.stockQty,
        'minLimit': m.minLimit,
        'consumerPrice': m.consumerPrice,
        'wholesalePrice': m.wholesalePrice,
      };

  @override
  Future<void> replaceAll(String sourceKey, List<MaterialModel> items) async {
    final table = _localDb.getTableMap(sourceKey, 'materials');
    table.clear();
    for (final m in items) {
      table[m.guid] = _toMap(m);
    }
    await _localDb.putSnapshot(sourceKey, _listMarkerKey, {'count': items.length});
    await _localDb.refreshStats(sourceKey);
  }

  @override
  Future<void> upsert(String sourceKey, List<MaterialModel> items) async {
    final table = _localDb.getTableMap(sourceKey, 'materials');
    for (final m in items) {
      table[m.guid] = _toMap(m);
    }
    await _localDb.commit();
    await _localDb.refreshStats(sourceKey);
  }

  @override
  Future<bool> hasCachedList(String sourceKey) async {
    if (await _localDb.hasSnapshot(sourceKey, _listMarkerKey)) return true;
    return _localDb.getTableMap(sourceKey, 'materials').isNotEmpty;
  }

  @override
  Future<List<MaterialModel>> query({
    required String sourceKey,
    String search = '',
    bool lowStockOnly = false,
    int limit = 100,
  }) async {
    final table = _localDb.getTableMap(sourceKey, 'materials');
    final q = search.trim().toLowerCase();

    final list = table.values
        .whereType<Map>()
        .map((e) => MaterialModel.fromJson(Map<String, dynamic>.from(e)))
        .where((m) {
      if (q.isNotEmpty) {
        final match = m.name.toLowerCase().contains(q) ||
            m.code.toLowerCase().contains(q) ||
            m.barCode.toLowerCase().contains(q);
        if (!match) return false;
      }
      if (lowStockOnly && !m.isLowStock) return false;
      return true;
    }).toList();

    list.sort((a, b) {
      final c = a.code.compareTo(b.code);
      return c != 0 ? c : a.name.compareTo(b.name);
    });

    return list.take(limit).toList();
  }

  @override
  Future<void> replaceStoreStock(
    String sourceKey,
    String materialGuid,
    List<MaterialStoreStockModel> items,
  ) async {
    final stocks = _localDb.getTableMap(sourceKey, 'material_stocks');
    stocks[materialGuid] = items
        .map((s) => {
              'storeGuid': s.storeGuid,
              'storeCode': s.storeCode,
              'storeName': s.storeName,
              'qty': s.qty,
              'reservedQty': s.reservedQty,
            })
        .toList();
    await _localDb.putSnapshot(
      sourceKey,
      _stockMarkerKey(materialGuid),
      {'count': items.length},
    );
  }

  @override
  Future<List<MaterialStoreStockModel>?> getStoreStock(
    String sourceKey,
    String materialGuid,
  ) async {
    final hasCached = await _localDb.hasSnapshot(
      sourceKey,
      _stockMarkerKey(materialGuid),
    );
    final raw = _localDb.getTableMap(sourceKey, 'material_stocks')[materialGuid];
    if (!hasCached && raw == null) return null;
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => MaterialStoreStockModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
