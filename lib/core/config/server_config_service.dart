import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServerConfigService extends GetxService {
  static const String _hostKey = 'server_host';
  static const String _portKey = 'server_port';
  static const String _sourceKey = 'erp_source';
  static const String _apiKeyKey = 'server_api_key';

  static const String _radarDiscountKey = 'radar_high_discount_percent';
  static const String _radarUnpostedKey = 'radar_unposted_hours';
  static const String _radarStagnantDaysKey = 'radar_stagnant_debt_days';
  static const String _radarMinBalanceKey = 'radar_min_stagnant_balance';

  static const String defaultHost = '192.168.43.51';
  static const int defaultPort = 8085;
  static const String defaultSource = 'idari';

  static const double defaultRadarDiscountPercent = 10.0;
  static const int defaultRadarUnpostedHours = 24;
  static const int defaultRadarStagnantDays = 30;
  static const double defaultRadarMinBalance = 1.0;

  final RxString host = defaultHost.obs;
  final RxInt port = defaultPort.obs;
  final RxString erpSource = defaultSource.obs;
  final RxString apiKey = ''.obs;

  final RxDouble radarHighDiscountPercent = defaultRadarDiscountPercent.obs;
  final RxInt radarUnpostedHours = defaultRadarUnpostedHours.obs;
  final RxInt radarStagnantDebtDays = defaultRadarStagnantDays.obs;
  final RxDouble radarMinStagnantBalance = defaultRadarMinBalance.obs;

  late final SharedPreferences _prefs;

  Future<ServerConfigService> init() async {
    _prefs = await SharedPreferences.getInstance();
    host.value = _prefs.getString(_hostKey) ?? defaultHost;
    port.value = _prefs.getInt(_portKey) ?? defaultPort;
    erpSource.value = _prefs.getString(_sourceKey) ?? defaultSource;
    apiKey.value = _prefs.getString(_apiKeyKey) ?? '';

    radarHighDiscountPercent.value =
        _prefs.getDouble(_radarDiscountKey) ?? defaultRadarDiscountPercent;
    radarUnpostedHours.value =
        _prefs.getInt(_radarUnpostedKey) ?? defaultRadarUnpostedHours;
    radarStagnantDebtDays.value =
        _prefs.getInt(_radarStagnantDaysKey) ?? defaultRadarStagnantDays;
    radarMinStagnantBalance.value =
        _prefs.getDouble(_radarMinBalanceKey) ?? defaultRadarMinBalance;
    return this;
  }

  String get baseUrl => 'http://${host.value}:${port.value}/api/v1';

  String get erpSourceLabel =>
      erpSource.value == 'ameen' ? 'erp_ameen'.tr : 'erp_idari'.tr;

  Map<String, dynamic> get radarQueryParams => {
        'highDiscountPercent': radarHighDiscountPercent.value,
        'unpostedHours': radarUnpostedHours.value,
        'stagnantDebtDays': radarStagnantDebtDays.value,
        'minStagnantBalance': radarMinStagnantBalance.value,
      };

  Future<void> saveConfig(
    String newHost,
    int newPort, {
    String? newSource,
    String? newApiKey,
  }) async {
    final cleanedHost = newHost
        .trim()
        .replaceFirst(RegExp(r'^https?://'), '')
        .replaceAll('/', '');
    host.value = cleanedHost.isEmpty ? defaultHost : cleanedHost;
    port.value = newPort;
    if (newSource != null && newSource.trim().isNotEmpty) {
      erpSource.value = newSource.trim().toLowerCase();
      await _prefs.setString(_sourceKey, erpSource.value);
    }
    if (newApiKey != null) {
      apiKey.value = newApiKey.trim();
      await _prefs.setString(_apiKeyKey, apiKey.value);
    }
    await _prefs.setString(_hostKey, host.value);
    await _prefs.setInt(_portKey, port.value);
  }

  Future<void> saveRadarThresholds({
    required double highDiscountPercent,
    required int unpostedHours,
    required int stagnantDebtDays,
    required double minStagnantBalance,
  }) async {
    radarHighDiscountPercent.value = highDiscountPercent.clamp(1.0, 100.0);
    radarUnpostedHours.value = unpostedHours.clamp(1, 720);
    radarStagnantDebtDays.value = stagnantDebtDays.clamp(1, 3650);
    radarMinStagnantBalance.value = minStagnantBalance.clamp(0.0, 1e12);

    await _prefs.setDouble(_radarDiscountKey, radarHighDiscountPercent.value);
    await _prefs.setInt(_radarUnpostedKey, radarUnpostedHours.value);
    await _prefs.setInt(_radarStagnantDaysKey, radarStagnantDebtDays.value);
    await _prefs.setDouble(_radarMinBalanceKey, radarMinStagnantBalance.value);
  }
}
