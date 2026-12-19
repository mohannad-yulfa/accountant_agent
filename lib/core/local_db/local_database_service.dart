import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../config/server_config_service.dart';

class LocalDatabaseService extends GetxService {
  static const String _cacheFileName = 'accountant_agent_cache_v1.json';

  final ServerConfigService _serverConfig;
  late final File _cacheFile;

  // Serialized write queue to prevent concurrent _flush() races on .tmp file
  Future<void> _writeQueue = Future<void>.value();

  // In-memory store persisted atomically to JSON file on disk
  // Structure: { sourceKey: { 'kv': {}, 'meta': {}, 'materials': {}, 'material_stocks': {}, 'customers': {}, 'customer_statements': {}, 'invoices': [], 'invoice_items': {} } }
  Map<String, dynamic> _store = <String, dynamic>{};

  LocalDatabaseService(this._serverConfig);

  final RxBool isOffline = false.obs;
  final Rxn<DateTime> lastSyncedAt = Rxn<DateTime>();
  final RxString cachedDatabaseName = ''.obs;
  final RxInt cachedMaterialsCount = 0.obs;
  final RxInt cachedCustomersCount = 0.obs;
  final RxInt cachedInvoicesCount = 0.obs;

  String get currentSource {
    final s = _serverConfig.erpSource.value.trim().toLowerCase();
    return s.isEmpty ? ServerConfigService.defaultSource : s;
  }

  Future<LocalDatabaseService> init() async {
    final supportDir = await getApplicationSupportDirectory();
    if (!await supportDir.exists()) {
      await supportDir.create(recursive: true);
    }

    _cacheFile = File(p.join(supportDir.path, _cacheFileName));
    if (await _cacheFile.exists()) {
      try {
        final raw = await _cacheFile.readAsString();
        if (raw.trim().isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            _store = Map<String, dynamic>.from(decoded);
          }
        }
      } catch (_) {
        _store = <String, dynamic>{};
      }
    }

    await refreshStats();

    ever<String>(_serverConfig.erpSource, (_) {
      refreshStats();
    });

    return this;
  }

  Map<String, dynamic> _bucket(String sourceKey) {
    final src = sourceKey.trim().toLowerCase();
    final existing = _store[src];
    if (existing is Map<String, dynamic>) return existing;
    if (existing is Map) {
      final casted = Map<String, dynamic>.from(existing);
      _store[src] = casted;
      return casted;
    }
    final created = <String, dynamic>{};
    _store[src] = created;
    return created;
  }

  Map<String, dynamic> _sectionMap(String sourceKey, String section) {
    final b = _bucket(sourceKey);
    final s = b[section];
    if (s is Map<String, dynamic>) return s;
    if (s is Map) {
      final casted = Map<String, dynamic>.from(s);
      b[section] = casted;
      return casted;
    }
    final created = <String, dynamic>{};
    b[section] = created;
    return created;
  }

  List<dynamic> _sectionList(String sourceKey, String section) {
    final b = _bucket(sourceKey);
    final s = b[section];
    if (s is List) return s;
    final created = <dynamic>[];
    b[section] = created;
    return created;
  }

  Future<void> _flush() {
    final snapshotJson = jsonEncode(_store);
    final completer = Completer<void>();

    _writeQueue = _writeQueue.catchError((_) {}).then((_) async {
      try {
        final tmp = File('${_cacheFile.path}.tmp');
        await tmp.writeAsString(snapshotJson, flush: true);
        try {
          if (await _cacheFile.exists()) {
            await _cacheFile.delete();
          }
          await tmp.rename(_cacheFile.path);
        } catch (_) {
          // Windows fallback if file lock prevents delete/rename
          await _cacheFile.writeAsString(snapshotJson, flush: true);
          try {
            if (await tmp.exists()) await tmp.delete();
          } catch (_) {}
        }
        completer.complete();
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });

    return completer.future;
  }

  Future<void> markOnline({String? sourceKey, String? databaseName}) async {
    final src = (sourceKey ?? currentSource).trim().toLowerCase();
    final now = DateTime.now();
    isOffline.value = false;

    final meta = _sectionMap(src, 'meta');
    final existingName =
        (databaseName != null && databaseName.trim().isNotEmpty)
            ? databaseName.trim()
            : (meta['database_name']?.toString() ?? '');

    meta['last_synced_at'] = now.toIso8601String();
    meta['database_name'] = existingName;
    await _flush();

    if (src == currentSource) {
      lastSyncedAt.value = now;
      if (existingName.isNotEmpty) {
        cachedDatabaseName.value = existingName;
      }
    }
  }

  Future<void> markOffline({String? sourceKey}) async {
    isOffline.value = true;
    await refreshStats(sourceKey ?? currentSource);
  }

  Future<void> refreshStats([String? sourceKey]) async {
    final src = (sourceKey ?? currentSource).trim().toLowerCase();
    final meta = _sectionMap(src, 'meta');

    final rawDt = meta['last_synced_at']?.toString();
    lastSyncedAt.value = rawDt != null ? DateTime.tryParse(rawDt) : null;
    cachedDatabaseName.value = meta['database_name']?.toString() ?? '';

    cachedMaterialsCount.value = _sectionMap(src, 'materials').length;
    cachedCustomersCount.value = _sectionMap(src, 'customers').length;
    cachedInvoicesCount.value = _sectionList(src, 'invoices').length;
  }

  Future<void> putSnapshot(
    String sourceKey,
    String snapshotKey,
    Map<String, dynamic> payload,
  ) async {
    final kv = _sectionMap(sourceKey, 'kv');
    kv[snapshotKey] = {
      'payload': payload,
      'updated_at': DateTime.now().toIso8601String(),
    };
    await _flush();
  }

  Future<Map<String, dynamic>?> getSnapshot(
    String sourceKey,
    String snapshotKey,
  ) async {
    final kv = _sectionMap(sourceKey, 'kv');
    final entry = kv[snapshotKey];
    if (entry is Map && entry['payload'] is Map) {
      return Map<String, dynamic>.from(entry['payload'] as Map);
    }
    return null;
  }

  Future<bool> hasSnapshot(String sourceKey, String snapshotKey) async {
    final kv = _sectionMap(sourceKey, 'kv');
    return kv.containsKey(snapshotKey);
  }

  Map<String, dynamic> getTableMap(String sourceKey, String table) =>
      _sectionMap(sourceKey, table);

  List<dynamic> getTableList(String sourceKey, String table) =>
      _sectionList(sourceKey, table);

  void setTableList(String sourceKey, String table, List<dynamic> items) {
    _bucket(sourceKey)[table] = items;
  }

  Future<void> commit() => _flush();

  Future<void> clearSourceCache([String? sourceKey]) async {
    final src = (sourceKey ?? currentSource).trim().toLowerCase();
    _store.remove(src);
    await _flush();
    await refreshStats(src);
  }

  Future<void> clearAllCache() async {
    _store.clear();
    await _flush();
    await refreshStats();
  }
}
