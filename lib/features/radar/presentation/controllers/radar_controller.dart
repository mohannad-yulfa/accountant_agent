import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/config/app_preferences_service.dart';
import '../../../../core/config/export_storage_config_service.dart';
import '../../../../core/config/server_config_service.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/file_saver_service.dart';
import '../../../../core/utils/formatters.dart';
import '../../../customers/domain/entities/customer_entities.dart';
import '../../../export/domain/entities/export_format.dart';
import '../../../export/domain/usecases/export_report_usecase.dart';
import '../../../invoices/domain/entities/invoice_entities.dart';
import '../../domain/entities/radar_entities.dart';
import '../../domain/usecases/radar_usecases.dart';

class RadarController extends GetxController {
  final GetRadarReportUseCase _getRadarReport;
  final ExportReportUseCase _exportReportUseCase;
  final FileSaverService _fileSaver;
  final ServerConfigService _serverConfig;
  final ExportStorageConfigService _storageConfig;
  final AppPreferencesService _prefs;

  RadarController({
    required GetRadarReportUseCase getRadarReport,
    required ExportReportUseCase exportReportUseCase,
    required FileSaverService fileSaver,
    required ServerConfigService serverConfig,
    required ExportStorageConfigService storageConfig,
    required AppPreferencesService prefs,
  })  : _getRadarReport = getRadarReport,
        _exportReportUseCase = exportReportUseCase,
        _fileSaver = fileSaver,
        _serverConfig = serverConfig,
        _storageConfig = storageConfig,
        _prefs = prefs;

  final GlobalKey reportCaptureKey = GlobalKey();

  final Rxn<RadarReportEntity> report = Rxn<RadarReportEntity>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt selectedFilter = 0.obs;
  final RxString sharingCustomerGuid = ''.obs;

  int get totalAlertsCount => report.value?.summary.totalAlerts ?? 0;
  int get criticalAlertsCount => report.value?.summary.criticalAlerts ?? 0;

  Map<String, dynamic> get exportQueryParams => _serverConfig.radarQueryParams;

  @override
  void onInit() {
    super.onInit();
    fetchRadar();
  }

  Future<void> fetchRadar({bool clearMemory = false}) async {
    if (clearMemory) {
      report.value = null;
    }

    if (report.value == null) {
      try {
        final cached = await _getRadarReport.cached();
        if (cached != null) {
          report.value = cached;
        }
      } catch (_) {}
    }

    isLoading.value = true;
    errorMessage.value = '';
    try {
      report.value = await _getRadarReport(
        highDiscountPercent: _serverConfig.radarHighDiscountPercent.value,
        unpostedHours: _serverConfig.radarUnpostedHours.value,
        stagnantDebtDays: _serverConfig.radarStagnantDebtDays.value,
        minStagnantBalance: _serverConfig.radarMinStagnantBalance.value,
      );
    } catch (e) {
      if (report.value == null) {
        errorMessage.value = e.toString();
      }
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(int index) {
    selectedFilter.value = index;
  }

  String buildReminderMessage(StagnantDebtAlertEntity customer) {
    final company = _storageConfig.sanitizedCompanyName;
    final balanceText = AppFormatters.number(customer.currentBalance);
    final days = customer.daysSinceLastPayment;

    if (_prefs.isArabic) {
      return 'السلام عليكم أستاذ ${customer.customerName}،\n'
          'تحية طيبة من $company.\n'
          'نودّ تذكيركم بلطف بأن رصيد حسابكم المستحق حالياً هو: $balanceText'
          '${days > 0 ? ' (منذ $days يوماً دون دفعة مسجلة)' : ''}.\n'
          'نرجو التكرم بمراجعة الحساب وترتيب السداد في أقرب وقت ممكن، ونشكر لكم تعاونكم المستمر.';
    }

    return 'Hello ${customer.customerName},\n'
        'Warm greetings from $company.\n'
        'This is a friendly reminder that your current outstanding balance is: $balanceText'
        '${days > 0 ? ' ($days days since last recorded payment)' : ''}.\n'
        'Please review the account and arrange payment at your earliest convenience. Thank you for your continued business.';
  }

  Future<void> shareTextReminder(StagnantDebtAlertEntity customer) async {
    final msg = buildReminderMessage(customer);
    await _fileSaver.shareTextMessage(
      msg,
      subject: '${'radar_reminder_subject'.tr} - ${customer.customerName}',
    );
  }

  Future<void> shareReminderWithStatementPdf(
    StagnantDebtAlertEntity customer,
  ) async {
    if (sharingCustomerGuid.value.isNotEmpty) return;
    sharingCustomerGuid.value = customer.customerGuid;
    try {
      final bytes = await _exportReportUseCase(
        endpoint: ApiEndpoints.exportCustomerStatement(customer.customerGuid),
        format: ExportFormat.pdf,
      );
      final msg = buildReminderMessage(customer);
      final fileName =
          'statement_${customer.customerNumber}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      await _fileSaver.shareBytesWithText(
        bytes: bytes,
        fileName: fileName,
        format: ExportFormat.pdf,
        text: msg,
      );
    } catch (e) {
      AppSnackbar.show(
        title: 'radar_reminder_fail_title'.tr,
        message: e.toString(),
        isError: true,
      );
    } finally {
      sharingCustomerGuid.value = '';
    }
  }

  Future<void> copyReminderMessage(StagnantDebtAlertEntity customer) async {
    final msg = buildReminderMessage(customer);
    await Clipboard.setData(ClipboardData(text: msg));
    AppSnackbar.show(
      title: 'radar_copied_title'.tr,
      message: 'radar_copied_body'.tr,
    );
  }

  void openInvoiceDetails(RiskyInvoiceAlertEntity alert) {
    final summary = InvoiceSummaryEntity(
      guid: alert.invoiceGuid,
      invoiceNumber: alert.invoiceNumber,
      invoiceType: alert.invoiceType,
      customerName: alert.customerName,
      invoiceDate: alert.invoiceDate,
      netTotal: alert.netTotal,
      totalDiscount: alert.totalDiscount,
      profits: alert.profits,
      paymentMethod: alert.paymentMethod,
      currencyCode: alert.currencyCode,
      isPosted: alert.isPosted,
    );
    Get.toNamed(AppRoutes.invoiceDetails, arguments: summary);
  }

  void openCustomerStatement(StagnantDebtAlertEntity alert) {
    final customer = CustomerEntity(
      guid: alert.customerGuid,
      number: alert.customerNumber,
      customerName: alert.customerName,
      mobile: alert.phone,
      phone1: '',
      phone2: '',
      currentBalance: alert.currentBalance,
    );
    Get.toNamed(AppRoutes.customerStatement, arguments: customer);
  }
}
