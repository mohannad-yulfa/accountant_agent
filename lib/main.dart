import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/bindings/initial_binding.dart';
import 'app/routes/app_routes.dart';
import 'core/config/app_preferences_service.dart';
import 'core/config/app_role_service.dart';
import 'core/config/export_storage_config_service.dart';
import 'core/config/server_config_service.dart';
import 'core/local_db/local_database_service.dart';
import 'core/localization/app_translations.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Get.putAsync<AppPreferencesService>(
    () => AppPreferencesService().init(),
  );
  await Get.putAsync<AppRoleService>(() => AppRoleService().init());
  await Get.putAsync<ExportStorageConfigService>(
    () => ExportStorageConfigService().init(),
  );
  final serverConfig = await Get.putAsync<ServerConfigService>(
    () => ServerConfigService().init(),
  );
  await Get.putAsync<LocalDatabaseService>(
    () => LocalDatabaseService(serverConfig).init(),
  );
  runApp(const AccountantAgentApp());
}

class AccountantAgentApp extends StatelessWidget {
  const AccountantAgentApp({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = Get.find<AppPreferencesService>();

    return Obx(
      () => GetMaterialApp(
        title: 'app_title'.tr,
        debugShowCheckedModeBanner: false,
        translations: AppTranslations(),
        locale: prefs.locale,
        fallbackLocale: const Locale('ar'),
        theme: AppTheme.lightOrange,
        darkTheme: AppTheme.darkOrange,
        themeMode: prefs.themeMode,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.shell,
        getPages: AppRoutes.pages,
        builder: (context, child) {
          final isAr =
              (Get.locale?.languageCode ?? prefs.languageCode.value) == 'ar';
          return Directionality(
            textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
