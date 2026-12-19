import 'package:get/get.dart';

import '../../core/config/app_preferences_service.dart';
import '../../core/config/app_role_service.dart';
import '../../core/config/export_storage_config_service.dart';
import '../../core/config/server_config_service.dart';
import '../../core/local_db/local_database_service.dart';
import '../../features/customers/presentation/views/customer_statement_view.dart';
import '../../features/dashboard/domain/usecases/dashboard_usecases.dart';
import '../../features/field_sales/presentation/views/field_sales_hub_view.dart';
import '../../features/field_sales/presentation/views/sales_order_editor_view.dart';
import '../../features/invoices/presentation/views/invoice_details_view.dart';
import '../../features/settings/domain/usecases/settings_usecases.dart';
import '../../features/settings/presentation/controllers/settings_controller.dart';
import '../../features/settings/presentation/views/settings_view.dart';
import '../../features/shell/presentation/views/main_shell_view.dart';
import '../../features/stocktake/presentation/views/barcode_scanner_view.dart';
import '../../features/stocktake/presentation/views/stocktake_list_view.dart';
import '../../features/stocktake/presentation/views/stocktake_session_view.dart';

class AppRoutes {
  static const String shell = '/';
  static const String settings = '/settings';
  static const String customerStatement = '/customer-statement';
  static const String invoiceDetails = '/invoice-details';
  static const String stocktakes = '/stocktakes';
  static const String stocktakeSession = '/stocktake-session';
  static const String barcodeScanner = '/barcode-scanner';
  static const String fieldSales = '/field-sales';
  static const String salesOrderEditor = '/sales-order-editor';

  static final List<GetPage> pages = [
    GetPage(name: shell, page: () => const MainShellView()),
    GetPage(
      name: settings,
      page: () => const SettingsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SettingsController>(
          () => SettingsController(
            config: Get.find<ServerConfigService>(),
            preferences: Get.find<AppPreferencesService>(),
            roleService: Get.find<AppRoleService>(),
            storageConfig: Get.find<ExportStorageConfigService>(),
            localDb: Get.find<LocalDatabaseService>(),
            getHealth: Get.find<GetHealthUseCase>(),
            triggerSync: Get.find<TriggerManualSyncUseCase>(),
          ),
        );
      }),
    ),
    GetPage(
      name: customerStatement,
      page: () => const CustomerStatementView(),
    ),
    GetPage(
      name: invoiceDetails,
      page: () => const InvoiceDetailsView(),
    ),
    GetPage(
      name: stocktakes,
      page: () => const StocktakeListView(),
    ),
    GetPage(
      name: stocktakeSession,
      page: () => const StocktakeSessionView(),
    ),
    GetPage(
      name: barcodeScanner,
      page: () => const BarcodeScannerView(),
    ),
    GetPage(
      name: fieldSales,
      page: () => const FieldSalesHubView(),
    ),
    GetPage(
      name: salesOrderEditor,
      page: () => const SalesOrderEditorView(),
    ),
  ];
}
