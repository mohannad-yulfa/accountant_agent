import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/config/server_config_service.dart';
import '../../../../core/local_db/local_database_service.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../materials/domain/entities/material_entities.dart';
import '../../../materials/domain/usecases/materials_usecases.dart';
import '../../domain/entities/stocktake_entities.dart';
import '../../domain/usecases/stocktake_usecases.dart';

class StocktakeController extends GetxController {
  final LoadStocktakesUseCase _loadStocktakes;
  final GetStocktakeDetailUseCase _getDetail;
  final SaveStocktakeDraftUseCase _saveDraft;
  final SubmitStocktakeUseCase _submitSession;
  final SyncPendingStocktakesUseCase _syncPending;
  final DeleteStocktakeUseCase _deleteSession;
  final GetMaterialsUseCase _getMaterials;
  final ServerConfigService _serverConfig;
  final LocalDatabaseService _localDb;

  StocktakeController({
    required LoadStocktakesUseCase loadStocktakes,
    required GetStocktakeDetailUseCase getDetail,
    required SaveStocktakeDraftUseCase saveDraft,
    required SubmitStocktakeUseCase submitSession,
    required SyncPendingStocktakesUseCase syncPending,
    required DeleteStocktakeUseCase deleteSession,
    required GetMaterialsUseCase getMaterials,
    required ServerConfigService serverConfig,
    required LocalDatabaseService localDb,
  })  : _loadStocktakes = loadStocktakes,
        _getDetail = getDetail,
        _saveDraft = saveDraft,
        _submitSession = submitSession,
        _syncPending = syncPending,
        _deleteSession = deleteSession,
        _getMaterials = getMaterials,
        _serverConfig = serverConfig,
        _localDb = localDb;

  final GlobalKey sessionCaptureKey = GlobalKey();

  final RxList<StocktakeSessionEntity> sessions =
      <StocktakeSessionEntity>[].obs;
  final Rxn<StocktakeSessionEntity> activeSession =
      Rxn<StocktakeSessionEntity>();
  final RxList<MaterialEntity> catalogMaterials = <MaterialEntity>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isSyncingPending = false.obs;
  final RxBool rapidIncrementMode = true.obs;
  final RxInt itemFilter = 0.obs; // 0=all, 1=discrepancies, 2=shortage, 3=surplus, 4=matched
  final RxString lastScannedFeedback = ''.obs;

  String get inboxWebUrl =>
      'http://${_serverConfig.host.value}:${_serverConfig.port.value}/inbox';

  int get pendingSyncCount =>
      sessions.where((s) => s.isPendingSync).length;

  int get activeDraftsCount =>
      sessions.where((s) => s.status == 'DRAFT' || s.isPendingSync).length;

  int get waitingAccountantCount =>
      sessions.where((s) => s.status == 'PENDING' && s.isSynced).length;

  int get approvedCount =>
      sessions.where((s) => s.status == 'APPROVED').length;

  List<StocktakeItemEntity> get filteredActiveItems {
    final s = activeSession.value;
    if (s == null) return const [];
    switch (itemFilter.value) {
      case 1:
        return s.items.where((i) => !i.isMatched).toList();
      case 2:
        return s.items.where((i) => i.isShortage).toList();
      case 3:
        return s.items.where((i) => i.isSurplus).toList();
      case 4:
        return s.items.where((i) => i.isMatched).toList();
      default:
        return s.items;
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadSessions();
  }

  Future<void> ensureCatalogLoaded() async {
    try {
      final cached = await _getMaterials.cached(limit: 5000);
      if (cached != null && cached.isNotEmpty) {
        catalogMaterials.assignAll(cached);
      }
      final remote = await _getMaterials(limit: 500);
      if (remote.isNotEmpty) {
        catalogMaterials.assignAll(remote);
      }
    } catch (_) {
      final cached = await _getMaterials.cached(limit: 5000);
      if (cached != null) {
        catalogMaterials.assignAll(cached);
      }
    }
  }

  Future<void> loadSessions({bool clearMemory = false}) async {
    if (clearMemory) {
      sessions.clear();
      activeSession.value = null;
    }

    if (sessions.isEmpty) {
      try {
        sessions.assignAll(await _loadStocktakes.localOnly());
      } catch (_) {}
    }

    isLoading.value = true;
    try {
      if (pendingSyncCount > 0) {
        await _syncPending();
      }
      sessions.assignAll(await _loadStocktakes());
    } catch (_) {
      // Keep local list offline
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> syncPendingNow() async {
    if (isSyncingPending.value) return;
    isSyncingPending.value = true;
    try {
      final count = await _syncPending();
      sessions.assignAll(await _loadStocktakes());
      if (count > 0) {
        AppSnackbar.show(
          title: 'st_sync_done_title'.tr,
          message: 'st_sync_done_body'.trParams({'count': '$count'}),
        );
      } else {
        AppSnackbar.show(
          title: 'st_sync_none_title'.tr,
          message: 'st_sync_none_body'.tr,
          isWarning: true,
        );
      }
    } finally {
      isSyncingPending.value = false;
    }
  }

  Future<void> createNewSession({
    required String title,
    required String warehouseName,
    required String createdBy,
    required String notes,
    required bool preloadAllMaterials,
  }) async {
    if (preloadAllMaterials) {
      await ensureCatalogLoaded();
    } else {
      ensureCatalogLoaded();
    }

    final nowIso = DateTime.now().toUtc().toIso8601String();
    final id = 'st_${DateTime.now().millisecondsSinceEpoch}';
    final initialItems = preloadAllMaterials
        ? catalogMaterials
            .map(
              (m) => StocktakeItemEntity(
                materialGuid: m.guid,
                materialCode: m.code,
                materialName: m.name,
                barCode: m.barCode,
                unit: m.unit,
                systemQty: m.stockQty,
                actualQty: m.stockQty,
                unitPrice: m.wholesalePrice > 0
                    ? m.wholesalePrice
                    : m.consumerPrice,
              ),
            )
            .toList()
        : <StocktakeItemEntity>[];

    final session = StocktakeSessionEntity(
      id: id,
      sourceKey: _localDb.currentSource,
      title: title.trim().isEmpty
          ? 'st_default_session_title'.tr
          : title.trim(),
      warehouseName: warehouseName.trim().isEmpty
          ? 'st_default_warehouse'.tr
          : warehouseName.trim(),
      createdBy: createdBy.trim().isEmpty
          ? 'st_default_user'.tr
          : createdBy.trim(),
      notes: notes.trim(),
      status: 'DRAFT',
      syncState: 'LOCAL_ONLY',
      accountantNotes: '',
      createdAtUtc: nowIso,
      updatedAtUtc: nowIso,
      items: initialItems,
    );

    sessions.insert(0, session);
    activeSession.value = session;
    itemFilter.value = 0;
    lastScannedFeedback.value = '';
    Get.toNamed(AppRoutes.stocktakeSession);
    _saveDraft(session).catchError((_) {});
  }

  Future<void> openSession(StocktakeSessionEntity session) async {
    activeSession.value = session;
    itemFilter.value = 0;
    lastScannedFeedback.value = '';
    Get.toNamed(AppRoutes.stocktakeSession);

    ensureCatalogLoaded();
    final detailed = await _getDetail(session.id);
    if (detailed != null) {
      activeSession.value = detailed;
      _replaceInList(detailed);
    }
  }

  /// Look up material by exact barcode/code (instant offline), returns matches.
  List<MaterialEntity> findCatalogMatches(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return catalogMaterials;

    final exact = catalogMaterials
        .where(
          (m) =>
              (m.barCode.isNotEmpty && m.barCode.toLowerCase() == q) ||
              m.code.toLowerCase() == q,
        )
        .toList();
    if (exact.isNotEmpty) return exact;

    return catalogMaterials
        .where(
          (m) =>
              m.barCode.toLowerCase().contains(q) ||
              m.code.toLowerCase().contains(q) ||
              m.name.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<void> addOrIncrementScannedMaterial(
    MaterialEntity material, {
    double? explicitQty,
    String? notes,
  }) async {
    final current = activeSession.value;
    if (current == null || !current.isEditable) return;

    final list = List<StocktakeItemEntity>.from(current.items);
    final idx = list.indexWhere((i) => i.materialGuid == material.guid);

    double newQty;
    if (idx >= 0) {
      final existing = list[idx];
      newQty = explicitQty ?? (existing.actualQty + 1.0);
      list[idx] = existing.copyWith(
        actualQty: newQty < 0 ? 0 : newQty,
        notes: notes ?? existing.notes,
      );
      // Move recently scanned item to top for instant visibility
      final moved = list.removeAt(idx);
      list.insert(0, moved);
    } else {
      newQty = explicitQty ?? 1.0;
      list.insert(
        0,
        StocktakeItemEntity(
          materialGuid: material.guid,
          materialCode: material.code,
          materialName: material.name,
          barCode: material.barCode,
          unit: material.unit,
          systemQty: material.stockQty,
          actualQty: newQty < 0 ? 0 : newQty,
          unitPrice: material.wholesalePrice > 0
              ? material.wholesalePrice
              : material.consumerPrice,
          notes: notes ?? '',
        ),
      );
    }

    HapticFeedback.lightImpact();
    lastScannedFeedback.value =
        '${material.name}  ➜  ${newQty.toStringAsFixed(newQty % 1 == 0 ? 0 : 2)} ${material.unit}';
    await _persistActiveItems(list);
  }

  Future<void> adjustItemQty(String materialGuid, double delta) async {
    final current = activeSession.value;
    if (current == null || !current.isEditable) return;

    final list = List<StocktakeItemEntity>.from(current.items);
    final idx = list.indexWhere((i) => i.materialGuid == materialGuid);
    if (idx < 0) return;

    final next = (list[idx].actualQty + delta);
    list[idx] = list[idx].copyWith(actualQty: next < 0 ? 0 : next);
    await _persistActiveItems(list);
  }

  Future<void> updateItemQty(
    String materialGuid,
    double qty, {
    String? notes,
  }) async {
    final current = activeSession.value;
    if (current == null || !current.isEditable) return;

    final list = List<StocktakeItemEntity>.from(current.items);
    final idx = list.indexWhere((i) => i.materialGuid == materialGuid);
    if (idx < 0) return;

    list[idx] = list[idx].copyWith(
      actualQty: qty < 0 ? 0 : qty,
      notes: notes ?? list[idx].notes,
    );
    await _persistActiveItems(list);
  }

  Future<void> removeItem(String materialGuid) async {
    final current = activeSession.value;
    if (current == null || !current.isEditable) return;

    final list = current.items
        .where((i) => i.materialGuid != materialGuid)
        .toList();
    await _persistActiveItems(list);
  }

  Future<void> _persistActiveItems(List<StocktakeItemEntity> items) async {
    final current = activeSession.value;
    if (current == null) return;

    final updated = current.copyWith(
      items: items,
      status: current.status == 'REJECTED' ? 'DRAFT' : current.status,
      syncState: current.syncState == 'SYNCED' ? 'LOCAL_ONLY' : current.syncState,
      updatedAtUtc: DateTime.now().toUtc().toIso8601String(),
    );
    activeSession.value = updated;
    _replaceInList(updated);
    await _saveDraft(updated);
  }

  Future<void> submitActiveSession() async {
    final current = activeSession.value;
    if (current == null || isSubmitting.value) return;

    if (current.items.isEmpty) {
      AppSnackbar.show(
        title: 'st_empty_submit_title'.tr,
        message: 'st_empty_submit_body'.tr,
        isWarning: true,
      );
      return;
    }

    isSubmitting.value = true;
    try {
      final result = await _submitSession(current);
      activeSession.value = result;
      _replaceInList(result);

      if (result.isSynced) {
        AppSnackbar.show(
          title: 'st_submitted_online_title'.tr,
          message: 'st_submitted_online_body'.tr,
        );
      } else {
        AppSnackbar.show(
          title: 'st_queued_offline_title'.tr,
          message: 'st_queued_offline_body'.tr,
          isWarning: true,
        );
      }
    } catch (e) {
      AppSnackbar.show(
        title: 'st_submit_fail_title'.tr,
        message: e.toString(),
        isError: true,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> deleteSession(StocktakeSessionEntity session) async {
    await _deleteSession(session);
    sessions.removeWhere((s) => s.id == session.id);
    if (activeSession.value?.id == session.id) {
      activeSession.value = null;
      Get.back();
    }
    AppSnackbar.show(
      title: 'st_deleted_title'.tr,
      message: 'st_deleted_body'.tr,
    );
  }

  Future<void> copyInboxUrl() async {
    await Clipboard.setData(ClipboardData(text: inboxWebUrl));
    AppSnackbar.show(
      title: 'st_inbox_copied_title'.tr,
      message: inboxWebUrl,
    );
  }

  void _replaceInList(StocktakeSessionEntity updated) {
    final idx = sessions.indexWhere((s) => s.id == updated.id);
    if (idx >= 0) {
      sessions[idx] = updated;
    } else {
      sessions.insert(0, updated);
    }
  }
}
