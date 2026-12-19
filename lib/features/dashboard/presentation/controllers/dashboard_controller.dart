import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../customers/presentation/controllers/customers_controller.dart';
import '../../../invoices/presentation/controllers/invoices_controller.dart';
import '../../../materials/presentation/controllers/materials_controller.dart';
import '../../../radar/presentation/controllers/radar_controller.dart';
import '../../../field_sales/presentation/controllers/field_sales_controller.dart';
import '../../../stocktake/presentation/controllers/stocktake_controller.dart';
import '../../../settings/domain/usecases/settings_usecases.dart';
import '../../../shell/presentation/controllers/main_shell_controller.dart';
import '../../domain/entities/dashboard_entities.dart';
import '../../domain/usecases/dashboard_usecases.dart';

class DashboardController extends GetxController {
  final GetHealthUseCase _getHealth;
  final GetDashboardSummaryUseCase _getSummary;
  final GetDashboardAnalyticsUseCase _getAnalytics;
  final TriggerManualSyncUseCase _triggerManualSync;

  DashboardController({
    required GetHealthUseCase getHealth,
    required GetDashboardSummaryUseCase getSummary,
    required GetDashboardAnalyticsUseCase getAnalytics,
    required TriggerManualSyncUseCase triggerManualSync,
  })  : _getHealth = getHealth,
        _getSummary = getSummary,
        _getAnalytics = getAnalytics,
        _triggerManualSync = triggerManualSync;

  final GlobalKey reportCaptureKey = GlobalKey();

  final Rxn<HealthEntity> health = Rxn<HealthEntity>();
  final Rxn<DashboardSummaryEntity> summary = Rxn<DashboardSummaryEntity>();
  final Rxn<DashboardAnalyticsEntity> analytics =
      Rxn<DashboardAnalyticsEntity>();
  final RxBool isLoading = false.obs;
  final RxBool isSyncing = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> _hydrateFromCache() async {
    try {
      final cached = await Future.wait([
        _getHealth.cached(),
        _getSummary.cached(),
        _getAnalytics.cached(),
      ]);
      final h = cached[0] as HealthEntity?;
      final s = cached[1] as DashboardSummaryEntity?;
      final a = cached[2] as DashboardAnalyticsEntity?;
      if (h != null) health.value = h;
      if (s != null) summary.value = s;
      if (a != null) analytics.value = a;
    } catch (_) {}
  }

  Future<void> loadAll({bool clearMemory = false}) async {
    if (clearMemory) {
      health.value = null;
      summary.value = null;
      analytics.value = null;
    }

    if (summary.value == null) {
      await _hydrateFromCache();
    }

    isLoading.value = true;
    errorMessage.value = '';
    try {
      final results = await Future.wait([
        _getHealth(),
        _getSummary(),
        _getAnalytics(),
      ]);
      health.value = results[0] as HealthEntity;
      summary.value = results[1] as DashboardSummaryEntity;
      analytics.value = results[2] as DashboardAnalyticsEntity;
    } catch (e) {
      if (summary.value == null) {
        errorMessage.value = e.toString();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshAllTabs({bool clearMemory = false}) async {
    await Future.wait([
      loadAll(clearMemory: clearMemory),
      Get.find<MaterialsController>().fetchMaterials(clearMemory: clearMemory),
      Get.find<CustomersController>().fetchCustomers(clearMemory: clearMemory),
      Get.find<InvoicesController>().fetchInvoices(clearMemory: clearMemory),
      Get.find<RadarController>().fetchRadar(clearMemory: clearMemory),
      Get.find<StocktakeController>().loadSessions(clearMemory: clearMemory),
      Get.find<FieldSalesController>().loadAll(clearMemory: clearMemory),
    ]);
  }

  Future<void> syncNow() async {
    if (isSyncing.value) return;
    isSyncing.value = true;
    try {
      final result = await _triggerManualSync();
      await refreshAllTabs();
      AppSnackbar.show(
        title: result.succeeded ? 'sync_done_title'.tr : 'sync_warn_title'.tr,
        message: result.message,
        isWarning: !result.succeeded,
      );
    } catch (e) {
      AppSnackbar.show(
        title: 'sync_fail_title'.tr,
        message: e.toString(),
        isError: true,
      );
    } finally {
      isSyncing.value = false;
    }
  }

  void openLowStockMaterials() {
    final materialsCtrl = Get.find<MaterialsController>();
    materialsCtrl.toggleLowStock(true);
    Get.find<MainShellController>().changeTab(1);
  }

  void openRadar() {
    Get.find<MainShellController>().changeTab(4);
  }
}
