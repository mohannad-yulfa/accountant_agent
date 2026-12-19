import 'package:get/get.dart';

import '../../core/config/app_preferences_service.dart';
import '../../core/config/app_role_service.dart';
import '../../core/config/export_storage_config_service.dart';
import '../../core/config/server_config_service.dart';
import '../../core/local_db/local_database_service.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/file_saver_service.dart';
import '../../core/utils/widget_capture_service.dart';

import '../../features/customers/data/datasources/customers_local_datasource.dart';
import '../../features/customers/data/datasources/customers_remote_datasource.dart';
import '../../features/customers/data/repositories/customers_repository_impl.dart';
import '../../features/customers/domain/repositories/customers_repository.dart';
import '../../features/customers/domain/usecases/customers_usecases.dart';
import '../../features/customers/presentation/controllers/customers_controller.dart';

import '../../features/dashboard/data/datasources/dashboard_local_datasource.dart';
import '../../features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/domain/usecases/dashboard_usecases.dart';
import '../../features/dashboard/presentation/controllers/dashboard_controller.dart';

import '../../features/export/data/datasources/export_remote_datasource.dart';
import '../../features/export/data/repositories/export_repository_impl.dart';
import '../../features/export/domain/repositories/export_repository.dart';
import '../../features/export/domain/usecases/export_report_usecase.dart';
import '../../features/export/presentation/controllers/export_controller.dart';

import '../../features/invoices/data/datasources/invoices_local_datasource.dart';
import '../../features/invoices/data/datasources/invoices_remote_datasource.dart';
import '../../features/invoices/data/repositories/invoices_repository_impl.dart';
import '../../features/invoices/domain/repositories/invoices_repository.dart';
import '../../features/invoices/domain/usecases/invoices_usecases.dart';
import '../../features/invoices/presentation/controllers/invoices_controller.dart';

import '../../features/materials/data/datasources/materials_local_datasource.dart';
import '../../features/materials/data/datasources/materials_remote_datasource.dart';
import '../../features/materials/data/repositories/materials_repository_impl.dart';
import '../../features/materials/domain/repositories/materials_repository.dart';
import '../../features/materials/domain/usecases/materials_usecases.dart';
import '../../features/materials/presentation/controllers/materials_controller.dart';

import '../../features/radar/data/datasources/radar_local_datasource.dart';
import '../../features/radar/data/datasources/radar_remote_datasource.dart';
import '../../features/radar/data/repositories/radar_repository_impl.dart';
import '../../features/radar/domain/repositories/radar_repository.dart';
import '../../features/radar/domain/usecases/radar_usecases.dart';
import '../../features/radar/presentation/controllers/radar_controller.dart';

import '../../features/settings/data/datasources/settings_remote_datasource.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/settings_usecases.dart';

import '../../features/shell/presentation/controllers/main_shell_controller.dart';

import '../../features/stocktake/data/datasources/stocktake_local_datasource.dart';
import '../../features/stocktake/data/datasources/stocktake_remote_datasource.dart';
import '../../features/stocktake/data/repositories/stocktake_repository_impl.dart';
import '../../features/stocktake/domain/repositories/stocktake_repository.dart';
import '../../features/stocktake/domain/usecases/stocktake_usecases.dart';
import '../../features/stocktake/presentation/controllers/stocktake_controller.dart';

import '../../features/field_sales/data/datasources/field_sales_local_datasource.dart';
import '../../features/field_sales/data/datasources/field_sales_remote_datasource.dart';
import '../../features/field_sales/data/repositories/field_sales_repository_impl.dart';
import '../../features/field_sales/domain/repositories/field_sales_repository.dart';
import '../../features/field_sales/domain/usecases/field_sales_usecases.dart';
import '../../features/field_sales/presentation/controllers/field_sales_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final config = Get.find<ServerConfigService>();
    final prefs = Get.find<AppPreferencesService>();
    final roleService = Get.find<AppRoleService>();
    final storageConfig = Get.find<ExportStorageConfigService>();
    final localDb = Get.find<LocalDatabaseService>();
    final dioClient = Get.put<DioClient>(DioClient(config), permanent: true);
    final fileSaver = Get.put<FileSaverService>(
      FileSaverService(storageConfig),
      permanent: true,
    );
    final widgetCapture =
        Get.put<WidgetCaptureService>(WidgetCaptureService(), permanent: true);

    // 1. Export Feature
    final exportRemote = Get.put<ExportRemoteDataSource>(
      ExportRemoteDataSourceImpl(dioClient),
      permanent: true,
    );
    final exportRepo = Get.put<ExportRepository>(
      ExportRepositoryImpl(exportRemote),
      permanent: true,
    );
    final exportUseCase =
        Get.put(ExportReportUseCase(exportRepo), permanent: true);
    Get.put(
      ExportController(
        exportUseCase,
        fileSaver,
        widgetCapture,
        storageConfig,
      ),
      permanent: true,
    );

    // 2. Settings / Sync Feature
    final settingsRemote = Get.put<SettingsRemoteDataSource>(
      SettingsRemoteDataSourceImpl(dioClient),
      permanent: true,
    );
    final settingsRepo = Get.put<SettingsRepository>(
      SettingsRepositoryImpl(settingsRemote),
      permanent: true,
    );
    final triggerSyncUseCase =
        Get.put(TriggerManualSyncUseCase(settingsRepo), permanent: true);

    // 3. Dashboard Feature
    final dashboardRemote = Get.put<DashboardRemoteDataSource>(
      DashboardRemoteDataSourceImpl(dioClient),
      permanent: true,
    );
    final dashboardLocal = Get.put<DashboardLocalDataSource>(
      DashboardLocalDataSourceImpl(localDb),
      permanent: true,
    );
    final dashboardRepo = Get.put<DashboardRepository>(
      DashboardRepositoryImpl(dashboardRemote, dashboardLocal, localDb),
      permanent: true,
    );
    final getHealth = Get.put(GetHealthUseCase(dashboardRepo), permanent: true);
    final getSummary =
        Get.put(GetDashboardSummaryUseCase(dashboardRepo), permanent: true);
    final getAnalytics =
        Get.put(GetDashboardAnalyticsUseCase(dashboardRepo), permanent: true);

    // 4. Materials Feature
    final materialsRemote = Get.put<MaterialsRemoteDataSource>(
      MaterialsRemoteDataSourceImpl(dioClient),
      permanent: true,
    );
    final materialsLocal = Get.put<MaterialsLocalDataSource>(
      MaterialsLocalDataSourceImpl(localDb),
      permanent: true,
    );
    final materialsRepo = Get.put<MaterialsRepository>(
      MaterialsRepositoryImpl(materialsRemote, materialsLocal, localDb),
      permanent: true,
    );
    final getMaterials =
        Get.put(GetMaterialsUseCase(materialsRepo), permanent: true);
    final getMaterialStock =
        Get.put(GetMaterialStoreStockUseCase(materialsRepo), permanent: true);

    // 5. Customers Feature
    final customersRemote = Get.put<CustomersRemoteDataSource>(
      CustomersRemoteDataSourceImpl(dioClient),
      permanent: true,
    );
    final customersLocal = Get.put<CustomersLocalDataSource>(
      CustomersLocalDataSourceImpl(localDb),
      permanent: true,
    );
    final customersRepo = Get.put<CustomersRepository>(
      CustomersRepositoryImpl(customersRemote, customersLocal, localDb),
      permanent: true,
    );
    final getCustomers =
        Get.put(GetCustomersUseCase(customersRepo), permanent: true);
    final getStatement =
        Get.put(GetCustomerStatementUseCase(customersRepo), permanent: true);

    // 6. Invoices Feature
    final invoicesRemote = Get.put<InvoicesRemoteDataSource>(
      InvoicesRemoteDataSourceImpl(dioClient),
      permanent: true,
    );
    final invoicesLocal = Get.put<InvoicesLocalDataSource>(
      InvoicesLocalDataSourceImpl(localDb),
      permanent: true,
    );
    final invoicesRepo = Get.put<InvoicesRepository>(
      InvoicesRepositoryImpl(invoicesRemote, invoicesLocal, localDb),
      permanent: true,
    );
    final getRecentInvoices =
        Get.put(GetRecentInvoicesUseCase(invoicesRepo), permanent: true);
    final getInvoiceItems =
        Get.put(GetInvoiceItemsUseCase(invoicesRepo), permanent: true);

    // 7. Financial Radar Feature
    final radarRemote = Get.put<RadarRemoteDataSource>(
      RadarRemoteDataSourceImpl(dioClient),
      permanent: true,
    );
    final radarLocal = Get.put<RadarLocalDataSource>(
      RadarLocalDataSourceImpl(localDb),
      permanent: true,
    );
    final radarRepo = Get.put<RadarRepository>(
      RadarRepositoryImpl(radarRemote, radarLocal, localDb),
      permanent: true,
    );
    final getRadarReport =
        Get.put(GetRadarReportUseCase(radarRepo), permanent: true);

    // 8. Smart Stocktake Feature (Phase 2)
    final stocktakeRemote = Get.put<StocktakeRemoteDataSource>(
      StocktakeRemoteDataSourceImpl(dioClient),
      permanent: true,
    );
    final stocktakeLocal = Get.put<StocktakeLocalDataSource>(
      StocktakeLocalDataSourceImpl(localDb),
      permanent: true,
    );
    final stocktakeRepo = Get.put<StocktakeRepository>(
      StocktakeRepositoryImpl(stocktakeRemote, stocktakeLocal, localDb),
      permanent: true,
    );
    final loadStocktakes =
        Get.put(LoadStocktakesUseCase(stocktakeRepo), permanent: true);
    final getStocktakeDetail =
        Get.put(GetStocktakeDetailUseCase(stocktakeRepo), permanent: true);
    final saveStocktakeDraft =
        Get.put(SaveStocktakeDraftUseCase(stocktakeRepo), permanent: true);
    final submitStocktake =
        Get.put(SubmitStocktakeUseCase(stocktakeRepo), permanent: true);
    final syncPendingStocktakes =
        Get.put(SyncPendingStocktakesUseCase(stocktakeRepo), permanent: true);
    final deleteStocktake =
        Get.put(DeleteStocktakeUseCase(stocktakeRepo), permanent: true);

    // 9. Field Sales Feature (Phase 3)
    final fieldSalesRemote = Get.put<FieldSalesRemoteDataSource>(
      FieldSalesRemoteDataSourceImpl(dioClient),
      permanent: true,
    );
    final fieldSalesLocal = Get.put<FieldSalesLocalDataSource>(
      FieldSalesLocalDataSourceImpl(localDb),
      permanent: true,
    );
    final fieldSalesRepo = Get.put<FieldSalesRepository>(
      FieldSalesRepositoryImpl(fieldSalesRemote, fieldSalesLocal, localDb),
      permanent: true,
    );
    final fieldSalesUseCases =
        Get.put(FieldSalesUseCases(fieldSalesRepo), permanent: true);

    // 10. Presentation Controllers
    Get.put(MainShellController(), permanent: true);
    Get.put(
      DashboardController(
        getHealth: getHealth,
        getSummary: getSummary,
        getAnalytics: getAnalytics,
        triggerManualSync: triggerSyncUseCase,
      ),
      permanent: true,
    );
    Get.put(
      MaterialsController(
        getMaterials: getMaterials,
        getStoreStock: getMaterialStock,
      ),
      permanent: true,
    );
    Get.put(
      CustomersController(
        getCustomers: getCustomers,
        getStatement: getStatement,
      ),
      permanent: true,
    );
    Get.put(
      InvoicesController(
        getRecentInvoices: getRecentInvoices,
        getInvoiceItems: getInvoiceItems,
      ),
      permanent: true,
    );
    Get.put(
      RadarController(
        getRadarReport: getRadarReport,
        exportReportUseCase: exportUseCase,
        fileSaver: fileSaver,
        serverConfig: config,
        storageConfig: storageConfig,
        prefs: prefs,
      ),
      permanent: true,
    );
    Get.put(
      StocktakeController(
        loadStocktakes: loadStocktakes,
        getDetail: getStocktakeDetail,
        saveDraft: saveStocktakeDraft,
        submitSession: submitStocktake,
        syncPending: syncPendingStocktakes,
        deleteSession: deleteStocktake,
        getMaterials: getMaterials,
        serverConfig: config,
        localDb: localDb,
      ),
      permanent: true,
    );
    Get.put(
      FieldSalesController(
        useCases: fieldSalesUseCases,
        getMaterials: getMaterials,
        getCustomers: getCustomers,
        exportReportUseCase: exportUseCase,
        fileSaver: fileSaver,
        roleService: roleService,
        storageConfig: storageConfig,
        prefs: prefs,
        localDb: localDb,
      ),
      permanent: true,
    );
  }
}
