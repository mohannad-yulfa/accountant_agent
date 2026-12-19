import '../../../../core/local_db/local_database_service.dart';
import '../models/customer_models.dart';

abstract class CustomersLocalDataSource {
  Future<void> replaceAll(String sourceKey, List<CustomerModel> items);
  Future<void> upsert(String sourceKey, List<CustomerModel> items);
  Future<bool> hasCachedList(String sourceKey);
  Future<List<CustomerModel>> query({
    required String sourceKey,
    String search = '',
    int limit = 100,
  });

  Future<void> replaceStatement(
    String sourceKey,
    String customerGuid,
    List<CustomerStatementLineModel> lines,
  );
  Future<List<CustomerStatementLineModel>?> getStatement(
    String sourceKey,
    String customerGuid, {
    int limit = 50,
  });
}

class CustomersLocalDataSourceImpl implements CustomersLocalDataSource {
  static const String _listMarkerKey = 'customers_list_synced';

  final LocalDatabaseService _localDb;

  CustomersLocalDataSourceImpl(this._localDb);

  String _statementMarkerKey(String guid) => 'cust_stmt_$guid';

  Map<String, dynamic> _toMap(CustomerModel c) => {
        'guid': c.guid,
        'number': c.number,
        'customerName': c.customerName,
        'mobile': c.mobile,
        'phone1': c.phone1,
        'phone2': c.phone2,
        'currentBalance': c.currentBalance,
      };

  @override
  Future<void> replaceAll(String sourceKey, List<CustomerModel> items) async {
    final table = _localDb.getTableMap(sourceKey, 'customers');
    table.clear();
    for (final c in items) {
      table[c.guid] = _toMap(c);
    }
    await _localDb.putSnapshot(sourceKey, _listMarkerKey, {'count': items.length});
    await _localDb.refreshStats(sourceKey);
  }

  @override
  Future<void> upsert(String sourceKey, List<CustomerModel> items) async {
    final table = _localDb.getTableMap(sourceKey, 'customers');
    for (final c in items) {
      table[c.guid] = _toMap(c);
    }
    await _localDb.commit();
    await _localDb.refreshStats(sourceKey);
  }

  @override
  Future<bool> hasCachedList(String sourceKey) async {
    if (await _localDb.hasSnapshot(sourceKey, _listMarkerKey)) return true;
    return _localDb.getTableMap(sourceKey, 'customers').isNotEmpty;
  }

  @override
  Future<List<CustomerModel>> query({
    required String sourceKey,
    String search = '',
    int limit = 100,
  }) async {
    final table = _localDb.getTableMap(sourceKey, 'customers');
    final q = search.trim().toLowerCase();

    final list = table.values
        .whereType<Map>()
        .map((e) => CustomerModel.fromJson(Map<String, dynamic>.from(e)))
        .where((c) {
      if (q.isEmpty) return true;
      return c.customerName.toLowerCase().contains(q) ||
          c.mobile.toLowerCase().contains(q) ||
          c.phone1.toLowerCase().contains(q) ||
          c.phone2.toLowerCase().contains(q) ||
          c.number.toString().contains(q);
    }).toList();

    list.sort((a, b) {
      final cmp = b.currentBalance.abs().compareTo(a.currentBalance.abs());
      return cmp != 0 ? cmp : a.customerName.compareTo(b.customerName);
    });

    return list.take(limit).toList();
  }

  @override
  Future<void> replaceStatement(
    String sourceKey,
    String customerGuid,
    List<CustomerStatementLineModel> lines,
  ) async {
    final stmts = _localDb.getTableMap(sourceKey, 'customer_statements');
    stmts[customerGuid] = lines
        .map((l) => {
              'entryLineGuid': l.entryLineGuid,
              'entryNumber': l.entryNumber,
              'entryType': l.entryType,
              'entryDate': l.entryDate,
              'debit': l.debit,
              'credit': l.credit,
              'notes': l.notes,
              'isPosted': l.isPosted,
            })
        .toList();
    await _localDb.putSnapshot(
      sourceKey,
      _statementMarkerKey(customerGuid),
      {'count': lines.length},
    );
  }

  @override
  Future<List<CustomerStatementLineModel>?> getStatement(
    String sourceKey,
    String customerGuid, {
    int limit = 50,
  }) async {
    final hasCached = await _localDb.hasSnapshot(
      sourceKey,
      _statementMarkerKey(customerGuid),
    );
    final raw =
        _localDb.getTableMap(sourceKey, 'customer_statements')[customerGuid];
    if (!hasCached && raw == null) return null;
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .take(limit)
        .map(
          (e) => CustomerStatementLineModel.fromJson(
            Map<String, dynamic>.from(e),
          ),
        )
        .toList();
  }
}
