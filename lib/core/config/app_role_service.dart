import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppRole {
  manager('manager'),
  storekeeper('storekeeper'),
  salesRep('sales_rep');

  final String key;
  const AppRole(this.key);

  static AppRole fromKey(String? raw) {
    return AppRole.values.firstWhere(
      (e) => e.key == raw,
      orElse: () => AppRole.manager,
    );
  }
}

class AppRoleService extends GetxService {
  static const String _roleKey = 'app_active_role';
  static const String _userNameKey = 'app_employee_name';
  static const String _managerPinKey = 'app_manager_pin';

  final Rx<AppRole> activeRole = AppRole.manager.obs;
  final RxString employeeName = ''.obs;
  final RxString managerPin = ''.obs;

  late final SharedPreferences _prefs;

  Future<AppRoleService> init() async {
    _prefs = await SharedPreferences.getInstance();
    activeRole.value = AppRole.fromKey(_prefs.getString(_roleKey));
    employeeName.value = _prefs.getString(_userNameKey) ?? '';
    managerPin.value = _prefs.getString(_managerPinKey) ?? '';
    return this;
  }

  bool get isManager => activeRole.value == AppRole.manager;
  bool get isStorekeeper => activeRole.value == AppRole.storekeeper;
  bool get isSalesRep => activeRole.value == AppRole.salesRep;

  bool get canViewFinancials => isManager;
  bool get canViewProfits => isManager;
  bool get canAccessRadar => isManager;
  bool get canAccessStocktake => isManager || isStorekeeper;
  bool get canAccessFieldSales => isManager || isSalesRep;
  bool get hasManagerPin => managerPin.value.trim().isNotEmpty;

  String get activeRoleLabel {
    switch (activeRole.value) {
      case AppRole.manager:
        return 'role_manager'.tr;
      case AppRole.storekeeper:
        return 'role_storekeeper'.tr;
      case AppRole.salesRep:
        return 'role_sales_rep'.tr;
    }
  }

  String get effectiveEmployeeName {
    final n = employeeName.value.trim();
    if (n.isNotEmpty) return n;
    switch (activeRole.value) {
      case AppRole.manager:
        return 'role_manager'.tr;
      case AppRole.storekeeper:
        return 'st_default_user'.tr;
      case AppRole.salesRep:
        return 'fs_default_rep'.tr;
    }
  }

  bool verifyManagerPin(String input) {
    if (!hasManagerPin) return true;
    return input.trim() == managerPin.value.trim();
  }

  Future<void> setRole(AppRole role) async {
    activeRole.value = role;
    await _prefs.setString(_roleKey, role.key);
  }

  Future<void> setEmployeeName(String name) async {
    employeeName.value = name.trim();
    await _prefs.setString(_userNameKey, employeeName.value);
  }

  Future<void> setManagerPin(String pin) async {
    managerPin.value = pin.trim();
    await _prefs.setString(_managerPinKey, managerPin.value);
  }
}
