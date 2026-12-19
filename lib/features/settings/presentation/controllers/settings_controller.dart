import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/config/app_preferences_service.dart';
import '../../../../core/config/app_role_service.dart';
import '../../../../core/config/export_storage_config_service.dart';
import '../../../../core/config/server_config_service.dart';
import '../../../../core/local_db/local_database_service.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../dashboard/domain/usecases/dashboard_usecases.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../radar/presentation/controllers/radar_controller.dart';
import '../../../shell/presentation/controllers/main_shell_controller.dart';
import '../../domain/usecases/settings_usecases.dart';

class SettingsController extends GetxController {
  final ServerConfigService _config;
  final AppPreferencesService preferences;
  final AppRoleService roleService;
  final ExportStorageConfigService storageConfig;
  final LocalDatabaseService localDb;
  final GetHealthUseCase _getHealth;
  final TriggerManualSyncUseCase _triggerSync;

  SettingsController({
    required ServerConfigService config,
    required this.preferences,
    required this.roleService,
    required this.storageConfig,
    required this.localDb,
    required GetHealthUseCase getHealth,
    required TriggerManualSyncUseCase triggerSync,
  })  : _config = config,
        _getHealth = getHealth,
        _triggerSync = triggerSync;

  late final TextEditingController hostCtrl;
  late final TextEditingController portCtrl;
  late final TextEditingController apiKeyCtrl;
  late final TextEditingController companyCtrl;
  late final TextEditingController employeeNameCtrl;

  late final TextEditingController radarDiscountCtrl;
  late final TextEditingController radarUnpostedHoursCtrl;
  late final TextEditingController radarStagnantDaysCtrl;
  late final TextEditingController radarMinBalanceCtrl;

  final RxString selectedSource = 'idari'.obs;
  final RxBool obscureApiKey = true.obs;
  final RxBool isTesting = false.obs;
  final RxBool isSyncing = false.obs;
  final RxBool isSavingRadar = false.obs;
  final RxBool isClearingCache = false.obs;
  final RxString statusMessage = ''.obs;
  final RxBool isSuccess = false.obs;

  @override
  void onInit() {
    super.onInit();
    hostCtrl = TextEditingController(text: _config.host.value);
    portCtrl = TextEditingController(text: _config.port.value.toString());
    apiKeyCtrl = TextEditingController(text: _config.apiKey.value);
    companyCtrl = TextEditingController(text: storageConfig.companyName.value);
    employeeNameCtrl =
        TextEditingController(text: roleService.employeeName.value);

    radarDiscountCtrl = TextEditingController(
      text: _config.radarHighDiscountPercent.value.toStringAsFixed(0),
    );
    radarUnpostedHoursCtrl = TextEditingController(
      text: _config.radarUnpostedHours.value.toString(),
    );
    radarStagnantDaysCtrl = TextEditingController(
      text: _config.radarStagnantDebtDays.value.toString(),
    );
    radarMinBalanceCtrl = TextEditingController(
      text: _config.radarMinStagnantBalance.value.toStringAsFixed(0),
    );

    selectedSource.value = _config.erpSource.value;
    localDb.refreshStats();
  }

  @override
  void onClose() {
    hostCtrl.dispose();
    portCtrl.dispose();
    apiKeyCtrl.dispose();
    companyCtrl.dispose();
    employeeNameCtrl.dispose();
    radarDiscountCtrl.dispose();
    radarUnpostedHoursCtrl.dispose();
    radarStagnantDaysCtrl.dispose();
    radarMinBalanceCtrl.dispose();
    super.onClose();
  }

  void toggleApiKeyVisibility() {
    obscureApiKey.value = !obscureApiKey.value;
  }

  Future<void> updateEmployeeName(String value) async {
    await roleService.setEmployeeName(value);
  }

  Future<bool> switchRole(AppRole target, {String? enteredPin}) async {
    if (target == AppRole.manager &&
        !roleService.isManager &&
        roleService.hasManagerPin) {
      if (!roleService.verifyManagerPin(enteredPin ?? '')) {
        AppSnackbar.show(
          title: 'role_pin_wrong_title'.tr,
          message: 'role_pin_wrong_body'.tr,
          isError: true,
        );
        return false;
      }
    }

    await roleService.setRole(target);
    Get.find<MainShellController>().changeTab(0);
    AppSnackbar.show(
      title: 'role_switched_title'.tr,
      message: 'role_switched_body'.trParams({
        'role': roleService.activeRoleLabel,
      }),
    );
    return true;
  }

  Future<bool> updateManagerPin({
    String? currentPin,
    required String newPin,
  }) async {
    if (roleService.hasManagerPin &&
        !roleService.verifyManagerPin(currentPin ?? '')) {
      AppSnackbar.show(
        title: 'role_pin_wrong_title'.tr,
        message: 'role_pin_wrong_body'.tr,
        isError: true,
      );
      return false;
    }

    await roleService.setManagerPin(newPin);
    AppSnackbar.show(
      title: 'role_pin_saved_title'.tr,
      message: newPin.trim().isEmpty
          ? 'role_pin_cleared_body'.tr
          : 'role_pin_saved_body'.tr,
    );
    return true;
  }

  Future<void> updateCompanyName(String value) async {
    await storageConfig.setCompanyName(value);
  }

  Future<void> selectStorageType(StorageLocationType type) async {
    await storageConfig.setLocationType(type);
    if (type == StorageLocationType.customDisk &&
        storageConfig.customDiskPath.value.isEmpty) {
      await browseCustomDirectory();
    }
  }

  Future<void> requestStoragePermission() async {
    final granted = await storageConfig.requestAndroidStoragePermission();
    if (granted) {
      final base = await storageConfig.resolveBaseDirectory();
      final res = await storageConfig.verifyAndPrepareCompanyTree(base);
      if (res.writable) {
        AppSnackbar.show(
          title: 'storage_perm_granted_title'.tr,
          message: res.companyTreePath,
        );
        return;
      }
    }

    AppSnackbar.show(
      title: 'storage_perm_needed_title'.tr,
      message: 'storage_perm_needed_body'.tr,
      isWarning: true,
    );
    await storageConfig.openSystemPermissionSettings();
  }

  Future<void> browseCustomDirectory() async {
    final result = await storageConfig.pickDirectoryForCurrentType();
    if (result == null) return;

    if (result.writable) {
      AppSnackbar.show(
        title: 'folder_verified_title'.tr,
        message: result.companyTreePath,
      );
    } else {
      AppSnackbar.show(
        title: 'storage_perm_needed_title'.tr,
        message: 'storage_folder_blocked_body'.trParams({
          'path': result.companyTreePath,
        }),
        isWarning: true,
      );
    }
  }

  Future<void> saveRadarSettings() async {
    if (isSavingRadar.value) return;
    isSavingRadar.value = true;
    try {
      final discount = double.tryParse(radarDiscountCtrl.text.trim()) ??
          ServerConfigService.defaultRadarDiscountPercent;
      final unposted = int.tryParse(radarUnpostedHoursCtrl.text.trim()) ??
          ServerConfigService.defaultRadarUnpostedHours;
      final stagnantDays = int.tryParse(radarStagnantDaysCtrl.text.trim()) ??
          ServerConfigService.defaultRadarStagnantDays;
      final minBalance = double.tryParse(radarMinBalanceCtrl.text.trim()) ??
          ServerConfigService.defaultRadarMinBalance;

      await _config.saveRadarThresholds(
        highDiscountPercent: discount,
        unpostedHours: unposted,
        stagnantDebtDays: stagnantDays,
        minStagnantBalance: minBalance,
      );

      radarDiscountCtrl.text =
          _config.radarHighDiscountPercent.value.toStringAsFixed(0);
      radarUnpostedHoursCtrl.text = _config.radarUnpostedHours.value.toString();
      radarStagnantDaysCtrl.text =
          _config.radarStagnantDebtDays.value.toString();
      radarMinBalanceCtrl.text =
          _config.radarMinStagnantBalance.value.toStringAsFixed(0);

      await Get.find<RadarController>().fetchRadar();
      AppSnackbar.show(
        title: 'radar_settings_saved_title'.tr,
        message: 'radar_settings_saved_body'.tr,
      );
    } finally {
      isSavingRadar.value = false;
    }
  }

  Future<void> saveAndTest() async {
    await storageConfig.setCompanyName(companyCtrl.text);
    final previousSource = _config.erpSource.value;
    final parsedPort =
        int.tryParse(portCtrl.text.trim()) ?? ServerConfigService.defaultPort;
    await _config.saveConfig(
      hostCtrl.text,
      parsedPort,
      newSource: selectedSource.value,
      newApiKey: apiKeyCtrl.text,
    );

    final sourceChanged = previousSource != _config.erpSource.value;

    isTesting.value = true;
    statusMessage.value = '';
    isSuccess.value = false;

    try {
      final health = await _getHealth(forceRemote: true);
      isSuccess.value = health.isUp;
      statusMessage.value = 'connection_ok'.trParams({
        'db': health.databaseName,
        'status': health.status,
      });
      _refreshAllTabs(clearMemory: sourceChanged);
    } catch (e) {
      isSuccess.value = false;
      statusMessage.value = e.toString();
      if (sourceChanged) {
        _refreshAllTabs(clearMemory: true);
      }
    } finally {
      isTesting.value = false;
    }
  }

  Future<void> syncNow() async {
    final previousSource = _config.erpSource.value;
    final parsedPort =
        int.tryParse(portCtrl.text.trim()) ?? ServerConfigService.defaultPort;
    await _config.saveConfig(
      hostCtrl.text,
      parsedPort,
      newSource: selectedSource.value,
      newApiKey: apiKeyCtrl.text,
    );

    final sourceChanged = previousSource != _config.erpSource.value;

    isSyncing.value = true;
    statusMessage.value = '';
    try {
      final result = await _triggerSync(source: selectedSource.value);
      isSuccess.value = result.succeeded;
      statusMessage.value = result.message;
      if (result.succeeded) {
        _refreshAllTabs(clearMemory: sourceChanged);
      }
    } catch (e) {
      isSuccess.value = false;
      statusMessage.value = e.toString();
    } finally {
      isSyncing.value = false;
    }
  }

  Future<void> clearCurrentSourceCache() async {
    if (isClearingCache.value) return;
    isClearingCache.value = true;
    try {
      await localDb.clearSourceCache();
      AppSnackbar.show(
        title: 'cache_cleared_title'.tr,
        message: 'cache_cleared_body'.tr,
      );
    } finally {
      isClearingCache.value = false;
    }
  }

  void _refreshAllTabs({bool clearMemory = false}) {
    Get.find<DashboardController>().refreshAllTabs(clearMemory: clearMemory);
  }
}
