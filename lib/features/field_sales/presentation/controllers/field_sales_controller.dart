import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/config/app_preferences_service.dart';
import '../../../../core/config/app_role_service.dart';
import '../../../../core/config/export_storage_config_service.dart';
import '../../../../core/local_db/local_database_service.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/file_saver_service.dart';
import '../../../../core/utils/formatters.dart';
import '../../../customers/domain/entities/customer_entities.dart';
import '../../../customers/domain/usecases/customers_usecases.dart';
import '../../../export/domain/entities/export_format.dart';
import '../../../export/domain/usecases/export_report_usecase.dart';
import '../../../materials/domain/entities/material_entities.dart';
import '../../../materials/domain/usecases/materials_usecases.dart';
import '../../domain/entities/field_sales_entities.dart';
import '../../domain/usecases/field_sales_usecases.dart';

class FieldSalesController extends GetxController {
  final FieldSalesUseCases _useCases;
  final GetMaterialsUseCase _getMaterials;
  final GetCustomersUseCase _getCustomers;
  final ExportReportUseCase _exportReportUseCase;
  final FileSaverService _fileSaver;
  final AppRoleService _roleService;
  final ExportStorageConfigService _storageConfig;
  final AppPreferencesService _prefs;
  final LocalDatabaseService _localDb;

  FieldSalesController({
    required FieldSalesUseCases useCases,
    required GetMaterialsUseCase getMaterials,
    required GetCustomersUseCase getCustomers,
    required ExportReportUseCase exportReportUseCase,
    required FileSaverService fileSaver,
    required AppRoleService roleService,
    required ExportStorageConfigService storageConfig,
    required AppPreferencesService prefs,
    required LocalDatabaseService localDb,
  })  : _useCases = useCases,
        _getMaterials = getMaterials,
        _getCustomers = getCustomers,
        _exportReportUseCase = exportReportUseCase,
        _fileSaver = fileSaver,
        _roleService = roleService,
        _storageConfig = storageConfig,
        _prefs = prefs,
        _localDb = localDb;

  final GlobalKey orderCaptureKey = GlobalKey();

  final RxList<SalesOrderEntity> orders = <SalesOrderEntity>[].obs;
  final RxList<CashReceiptEntity> receipts = <CashReceiptEntity>[].obs;
  final RxList<RepCustodySummaryEntity> custodyRows =
      <RepCustodySummaryEntity>[].obs;
  final Rxn<SalesOrderEntity> activeOrder = Rxn<SalesOrderEntity>();

  final RxList<CustomerEntity> catalogCustomers = <CustomerEntity>[].obs;
  final RxList<MaterialEntity> catalogMaterials = <MaterialEntity>[].obs;

  final RxInt hubTabIndex = 0.obs; // 0=Orders, 1=Receipts, 2=Custody
  final RxBool useWholesalePrices = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isSyncingQueue = false.obs;
  final RxString sharingItemId = ''.obs;

  String? get _scopedRepFilter =>
      _roleService.isSalesRep && _roleService.employeeName.value.trim().isNotEmpty
          ? _roleService.employeeName.value.trim()
          : null;

  int get pendingQueueCount =>
      orders.where((o) => o.isPendingSync).length +
      receipts.where((r) => r.isPendingSync).length;

  double get totalCashInHand {
    if (custodyRows.isNotEmpty) {
      return custodyRows.fold(0.0, (s, r) => s + r.totalCashInHand);
    }
    return receipts
        .where((r) => r.status == 'PENDING' || r.status == 'APPROVED')
        .fold(0.0, (s, r) => s + r.amount);
  }

  int get pendingOrdersCount =>
      orders.where((o) => o.status == 'PENDING').length;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> ensureCatalogsLoaded() async {
    try {
      final cachedM = await _getMaterials.cached(limit: 5000);
      if (cachedM != null && cachedM.isNotEmpty) {
        catalogMaterials.assignAll(cachedM);
      }
    } catch (_) {}

    try {
      final cachedC = await _getCustomers.cached(limit: 5000);
      if (cachedC != null && cachedC.isNotEmpty) {
        catalogCustomers.assignAll(cachedC);
      }
    } catch (_) {}

    try {
      final remoteM = await _getMaterials(limit: 500);
      if (remoteM.isNotEmpty) catalogMaterials.assignAll(remoteM);
    } catch (_) {}

    try {
      final remoteC = await _getCustomers(limit: 500);
      if (remoteC.isNotEmpty) catalogCustomers.assignAll(remoteC);
    } catch (_) {}
  }

  Future<void> loadAll({bool clearMemory = false}) async {
    if (clearMemory) {
      orders.clear();
      receipts.clear();
      custodyRows.clear();
      activeOrder.value = null;
    }

    if (orders.isEmpty) {
      try {
        orders.assignAll(await _useCases.loadLocalOrders());
      } catch (_) {}
    }
    if (receipts.isEmpty) {
      try {
        receipts.assignAll(await _useCases.loadLocalReceipts());
      } catch (_) {}
    }

    isLoading.value = true;
    try {
      if (pendingQueueCount > 0) {
        await _useCases.syncPendingQueue();
      }
      final rep = _scopedRepFilter;
      final results = await Future.wait([
        _useCases.loadOrders(repName: rep),
        _useCases.loadReceipts(repName: rep),
        _useCases.loadCustody(repName: rep),
      ]);
      orders.assignAll(results[0] as List<SalesOrderEntity>);
      receipts.assignAll(results[1] as List<CashReceiptEntity>);
      custodyRows.assignAll(results[2] as List<RepCustodySummaryEntity>);
    } catch (_) {
      // Offline cache already displayed
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> syncQueueNow() async {
    if (isSyncingQueue.value) return;
    isSyncingQueue.value = true;
    try {
      final count = await _useCases.syncPendingQueue();
      await loadAll();
      if (count > 0) {
        AppSnackbar.show(
          title: 'fs_sync_done_title'.tr,
          message: 'fs_sync_done_body'.trParams({'count': '$count'}),
        );
      } else {
        AppSnackbar.show(
          title: 'st_sync_none_title'.tr,
          message: 'st_sync_none_body'.tr,
          isWarning: true,
        );
      }
    } finally {
      isSyncingQueue.value = false;
    }
  }

  // ==================== SALES ORDERS ====================

  Future<void> startNewOrder({CustomerEntity? preselectedCustomer}) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final order = SalesOrderEntity(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      sourceKey: _localDb.currentSource,
      orderNumber: 0,
      customerGuid: preselectedCustomer?.guid ?? '',
      customerNumber: preselectedCustomer?.number ?? 0,
      customerName: preselectedCustomer?.customerName ?? '',
      customerPhone: preselectedCustomer?.primaryPhone ?? '',
      repName: _roleService.effectiveEmployeeName,
      paymentMethod: 'آجل',
      currencyCode: '',
      notes: '',
      status: 'DRAFT',
      syncState: 'LOCAL_ONLY',
      accountantNotes: '',
      createdAtUtc: nowIso,
      updatedAtUtc: nowIso,
      items: const [],
    );

    // Open editor screen IMMEDIATELY without blocking on network or disk
    orders.insert(0, order);
    activeOrder.value = order;
    Get.toNamed(AppRoutes.salesOrderEditor);

    // Persist draft and refresh materials/customers catalogs in background
    _useCases.saveOrderDraft(order).catchError((_) {});
    ensureCatalogsLoaded();
  }

  Future<void> openOrder(SalesOrderEntity order) async {
    activeOrder.value = order;
    Get.toNamed(AppRoutes.salesOrderEditor);

    ensureCatalogsLoaded();
    final detailed = await _useCases.getOrderDetail(order.id);
    if (detailed != null) {
      activeOrder.value = detailed;
      _replaceOrder(detailed);
    }
  }

  Future<void> setActiveOrderCustomer(CustomerEntity customer) async {
    final current = activeOrder.value;
    if (current == null || !current.isEditable) return;
    await _persistActiveOrder(
      current.copyWith(
        customerGuid: customer.guid,
        customerNumber: customer.number,
        customerName: customer.customerName,
        customerPhone: customer.mobile.isNotEmpty
            ? customer.mobile
            : (customer.phone1.isNotEmpty ? customer.phone1 : customer.phone2),
      ),
    );
  }

  Future<void> setActiveOrderMeta({
    String? paymentMethod,
    String? repName,
    String? notes,
  }) async {
    final current = activeOrder.value;
    if (current == null || !current.isEditable) return;
    await _persistActiveOrder(
      current.copyWith(
        paymentMethod: paymentMethod ?? current.paymentMethod,
        repName: repName ?? current.repName,
        notes: notes ?? current.notes,
      ),
    );
  }

  Future<void> addOrUpdateOrderItem(
    MaterialEntity material, {
    required double qty,
    required double unitPrice,
    double discount = 0.0,
    String notes = '',
  }) async {
    final current = activeOrder.value;
    if (current == null || !current.isEditable) return;

    final list = List<SalesOrderItemEntity>.from(current.items);
    final idx = list.indexWhere((i) => i.materialGuid == material.guid);

    final item = SalesOrderItemEntity(
      materialGuid: material.guid,
      materialCode: material.code,
      materialName: material.name,
      unit: material.unit,
      qty: qty <= 0 ? 1 : qty,
      unitPrice: unitPrice < 0 ? 0 : unitPrice,
      discount: discount < 0 ? 0 : discount,
      notes: notes.trim(),
    );

    if (idx >= 0) {
      list[idx] = item;
    } else {
      list.insert(0, item);
    }

    HapticFeedback.lightImpact();
    await _persistActiveOrder(current.copyWith(items: list));
  }

  Future<void> updateExistingOrderItem(
    String materialGuid, {
    required double qty,
    required double unitPrice,
    required double discount,
    required String notes,
  }) async {
    final current = activeOrder.value;
    if (current == null || !current.isEditable) return;

    final list = List<SalesOrderItemEntity>.from(current.items);
    final idx = list.indexWhere((i) => i.materialGuid == materialGuid);
    if (idx < 0) return;

    list[idx] = list[idx].copyWith(
      qty: qty <= 0 ? 1 : qty,
      unitPrice: unitPrice < 0 ? 0 : unitPrice,
      discount: discount < 0 ? 0 : discount,
      notes: notes.trim(),
    );
    await _persistActiveOrder(current.copyWith(items: list));
  }

  Future<void> adjustOrderItemQty(String materialGuid, double delta) async {
    final current = activeOrder.value;
    if (current == null || !current.isEditable) return;

    final list = List<SalesOrderItemEntity>.from(current.items);
    final idx = list.indexWhere((i) => i.materialGuid == materialGuid);
    if (idx < 0) return;

    final next = list[idx].qty + delta;
    if (next <= 0) {
      list.removeAt(idx);
    } else {
      list[idx] = list[idx].copyWith(qty: next);
    }
    await _persistActiveOrder(current.copyWith(items: list));
  }

  Future<void> removeOrderItem(String materialGuid) async {
    final current = activeOrder.value;
    if (current == null || !current.isEditable) return;
    final list =
        current.items.where((i) => i.materialGuid != materialGuid).toList();
    await _persistActiveOrder(current.copyWith(items: list));
  }

  Future<void> _persistActiveOrder(SalesOrderEntity order) async {
    final updated = order.copyWith(
      status: order.status == 'REJECTED' ? 'DRAFT' : order.status,
      syncState: order.syncState == 'SYNCED' ? 'LOCAL_ONLY' : order.syncState,
      updatedAtUtc: DateTime.now().toUtc().toIso8601String(),
    );
    activeOrder.value = updated;
    _replaceOrder(updated);
    await _useCases.saveOrderDraft(updated);
  }

  Future<void> submitActiveOrder() async {
    final current = activeOrder.value;
    if (current == null || isSubmitting.value) return;

    if (current.customerName.trim().isEmpty) {
      AppSnackbar.show(
        title: 'fs_pick_customer_first_title'.tr,
        message: 'fs_pick_customer_first_body'.tr,
        isWarning: true,
      );
      return;
    }

    if (current.items.isEmpty) {
      AppSnackbar.show(
        title: 'fs_empty_order_title'.tr,
        message: 'fs_empty_order_body'.tr,
        isWarning: true,
      );
      return;
    }

    isSubmitting.value = true;
    try {
      final result = await _useCases.submitOrder(current);
      activeOrder.value = result;
      _replaceOrder(result);
      await loadAll();

      if (result.isSynced) {
        AppSnackbar.show(
          title: 'fs_order_sent_title'.tr,
          message: 'fs_order_sent_body'.trParams({
            'num': '${result.orderNumber}',
          }),
        );
      } else {
        AppSnackbar.show(
          title: 'st_queued_offline_title'.tr,
          message: 'fs_queued_offline_body'.tr,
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

  Future<void> deleteOrder(SalesOrderEntity order) async {
    await _useCases.deleteOrder(order);
    orders.removeWhere((o) => o.id == order.id);
    if (activeOrder.value?.id == order.id) {
      activeOrder.value = null;
      Get.back();
    }
    AppSnackbar.show(
      title: 'st_deleted_title'.tr,
      message: 'fs_order_deleted_body'.tr,
    );
  }

  // ==================== CASH RECEIPTS ====================

  Future<CashReceiptEntity?> createAndSubmitReceipt({
    required CustomerEntity customer,
    required double amount,
    required String paymentMethod,
    required String currencyCode,
    required String referenceNo,
    required String notes,
    String? repName,
  }) async {
    if (amount <= 0) {
      AppSnackbar.show(
        title: 'fs_invalid_amount_title'.tr,
        message: 'fs_invalid_amount_body'.tr,
        isWarning: true,
      );
      return null;
    }

    final nowIso = DateTime.now().toUtc().toIso8601String();
    final draft = CashReceiptEntity(
      id: 'rcp_${DateTime.now().millisecondsSinceEpoch}',
      sourceKey: _localDb.currentSource,
      receiptNumber: 0,
      customerGuid: customer.guid,
      customerNumber: customer.number,
      customerName: customer.customerName,
      customerPhone: customer.mobile.isNotEmpty
          ? customer.mobile
          : (customer.phone1.isNotEmpty ? customer.phone1 : customer.phone2),
      repName: (repName != null && repName.trim().isNotEmpty)
          ? repName.trim()
          : _roleService.effectiveEmployeeName,
      amount: amount,
      currencyCode: currencyCode.trim(),
      paymentMethod: paymentMethod,
      referenceNo: referenceNo.trim(),
      notes: notes.trim(),
      status: 'PENDING',
      syncState: 'PENDING_SYNC',
      accountantNotes: '',
      createdAtUtc: nowIso,
      updatedAtUtc: nowIso,
    );

    isSubmitting.value = true;
    try {
      final result = await _useCases.submitReceipt(draft);
      _replaceReceipt(result);
      await loadAll();

      if (result.isSynced) {
        AppSnackbar.show(
          title: 'fs_receipt_sent_title'.tr,
          message: 'fs_receipt_sent_body'.trParams({
            'num': '${result.receiptNumber}',
          }),
        );
      } else {
        AppSnackbar.show(
          title: 'st_queued_offline_title'.tr,
          message: 'fs_queued_offline_body'.tr,
          isWarning: true,
        );
      }
      return result;
    } catch (e) {
      AppSnackbar.show(
        title: 'st_submit_fail_title'.tr,
        message: e.toString(),
        isError: true,
      );
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> deleteReceipt(CashReceiptEntity receipt) async {
    await _useCases.deleteReceipt(receipt);
    receipts.removeWhere((r) => r.id == receipt.id);
    await loadAll();
    AppSnackbar.show(
      title: 'st_deleted_title'.tr,
      message: 'fs_receipt_deleted_body'.tr,
    );
  }

  // ==================== WHATSAPP SHARING ====================

  String buildOrderWhatsAppText(SalesOrderEntity order) {
    final company = _storageConfig.sanitizedCompanyName;
    final numLabel = order.orderNumber > 0 ? '#${order.orderNumber}' : '';
    final lines = order.items
        .map(
          (i) =>
              '• ${i.materialName} (${AppFormatters.number(i.qty)} ${i.unit} × ${AppFormatters.number(i.unitPrice)}) = ${AppFormatters.number(i.lineTotal)}',
        )
        .join('\n');

    if (_prefs.isArabic) {
      return '🧾 *طلبية مبيعات $numLabel — $company*\n'
          'الزبون: ${order.customerName}\n'
          'المندوب: ${order.repName}  |  الدفع: ${order.paymentMethod}\n'
          'التاريخ: ${AppFormatters.dateTime(order.updatedAtUtc)}\n'
          '———————————\n'
          '$lines\n'
          '———————————\n'
          'الصافي: *${AppFormatters.currency(order.netTotal, symbol: order.currencyCode)}*'
          '${order.notes.isNotEmpty ? '\nملاحظات: ${order.notes}' : ''}';
    }

    return '🧾 *Sales Order $numLabel — $company*\n'
        'Customer: ${order.customerName}\n'
        'Rep: ${order.repName}  |  Payment: ${order.paymentMethod}\n'
        'Date: ${AppFormatters.dateTime(order.updatedAtUtc)}\n'
        '———————————\n'
        '$lines\n'
        '———————————\n'
        'Net Total: *${AppFormatters.currency(order.netTotal, symbol: order.currencyCode)}*'
        '${order.notes.isNotEmpty ? '\nNotes: ${order.notes}' : ''}';
  }

  String buildReceiptWhatsAppText(CashReceiptEntity receipt) {
    final company = _storageConfig.sanitizedCompanyName;
    final numLabel = receipt.receiptNumber > 0 ? '#${receipt.receiptNumber}' : '';

    if (_prefs.isArabic) {
      return '💵 *إيصال قبض $numLabel — $company*\n'
          'استلمنا من السيد: *${receipt.customerName}*\n'
          'المبلغ المقبوض: *${AppFormatters.currency(receipt.amount, symbol: receipt.currencyCode)}*\n'
          'طريقة الدفع: ${receipt.paymentMethod}'
          '${receipt.referenceNo.isNotEmpty ? ' (مرجع: ${receipt.referenceNo})' : ''}\n'
          'المندوب القابض: ${receipt.repName}\n'
          'التاريخ: ${AppFormatters.dateTime(receipt.createdAtUtc)}\n'
          '${receipt.notes.isNotEmpty ? 'البيان: ${receipt.notes}\n' : ''}'
          'شكراً لتعاونكم.';
    }

    return '💵 *Cash Receipt $numLabel — $company*\n'
        'Received from: *${receipt.customerName}*\n'
        'Amount: *${AppFormatters.currency(receipt.amount, symbol: receipt.currencyCode)}*\n'
        'Method: ${receipt.paymentMethod}'
        '${receipt.referenceNo.isNotEmpty ? ' (Ref: ${receipt.referenceNo})' : ''}\n'
        'Collected by: ${receipt.repName}\n'
        'Date: ${AppFormatters.dateTime(receipt.createdAtUtc)}\n'
        '${receipt.notes.isNotEmpty ? 'Notes: ${receipt.notes}\n' : ''}'
        'Thank you.';
  }

  Future<void> shareOrderText(SalesOrderEntity order) async {
    await _fileSaver.shareTextMessage(buildOrderWhatsAppText(order));
  }

  Future<void> shareReceiptText(CashReceiptEntity receipt) async {
    await _fileSaver.shareTextMessage(buildReceiptWhatsAppText(receipt));
  }

  Future<void> shareReceiptWithPdf(CashReceiptEntity receipt) async {
    if (!receipt.isSynced) {
      return shareReceiptText(receipt);
    }
    if (sharingItemId.value.isNotEmpty) return;
    sharingItemId.value = receipt.id;
    try {
      final bytes = await _exportReportUseCase(
        endpoint: ApiEndpoints.exportCashReceipt(receipt.id),
        format: ExportFormat.pdf,
      );
      await _fileSaver.shareBytesWithText(
        bytes: bytes,
        fileName: 'cash_receipt_${receipt.receiptNumber}.pdf',
        format: ExportFormat.pdf,
        text: buildReceiptWhatsAppText(receipt),
      );
    } catch (_) {
      await shareReceiptText(receipt);
    } finally {
      sharingItemId.value = '';
    }
  }

  void _replaceOrder(SalesOrderEntity updated) {
    final idx = orders.indexWhere((o) => o.id == updated.id);
    if (idx >= 0) {
      orders[idx] = updated;
    } else {
      orders.insert(0, updated);
    }
  }

  void _replaceReceipt(CashReceiptEntity updated) {
    final idx = receipts.indexWhere((r) => r.id == updated.id);
    if (idx >= 0) {
      receipts[idx] = updated;
    } else {
      receipts.insert(0, updated);
    }
  }
}
