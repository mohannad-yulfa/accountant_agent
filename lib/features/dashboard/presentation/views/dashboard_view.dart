import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/config/app_preferences_service.dart';
import '../../../../core/config/server_config_service.dart';
import '../../../../core/local_db/local_database_service.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/charts/area_line_chart_card.dart';
import '../../../../core/widgets/charts/bar_chart_card.dart';
import '../../../../core/widgets/charts/donut_chart_card.dart';
import '../../../../core/widgets/export_action_button.dart';
import '../../../../core/widgets/header_icon_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../radar/presentation/controllers/radar_controller.dart';
import '../../../field_sales/presentation/controllers/field_sales_controller.dart';
import '../../../stocktake/presentation/controllers/stocktake_controller.dart';
import '../../../shell/presentation/controllers/main_shell_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/dashboard_hero_card.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final serverConfig = Get.find<ServerConfigService>();
    final prefs = Get.find<AppPreferencesService>();
    final shellCtrl = Get.find<MainShellController>();
    final localDb = Get.find<LocalDatabaseService>();
    final radarCtrl = Get.find<RadarController>();
    final stocktakeCtrl = Get.find<StocktakeController>();
    final fieldSalesCtrl = Get.find<FieldSalesController>();

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.summary.value == null) {
            return Center(
              child: CircularProgressIndicator(color: p.primary),
            );
          }

          if (controller.errorMessage.value.isNotEmpty &&
              controller.summary.value == null) {
            return AppErrorCard(
              message: controller.errorMessage.value,
              onRetry: controller.loadAll,
              onSecondaryAction: () => Get.toNamed(AppRoutes.settings),
              secondaryLabel: 'configure_ip'.tr,
            );
          }

          final data = controller.summary.value;
          final analytics = controller.analytics.value;
          final health = controller.health.value;
          if (data == null) return const SizedBox.shrink();

          final isOffline = localDb.isOffline.value;
          final isHealthy = !isOffline && (health == null || health.isUp);

          return RefreshIndicator(
            color: p.primary,
            backgroundColor: p.surface,
            onRefresh: controller.loadAll,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                // 1. Executive Header with Live Theme, Language, Export (PDF/CSV/PNG), Sync & Settings
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'dashboard_title'.tr,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: p.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: isOffline ? p.warning : (isHealthy ? p.success : p.danger),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  health != null && health.databaseName.isNotEmpty
                                      ? '${health.databaseName}${health.serverTime.isNotEmpty ? " • ${AppFormatters.dateTime(health.serverTime)}" : ""}'
                                      : '${serverConfig.erpSourceLabel} • ${serverConfig.host.value}:${serverConfig.port.value}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: p.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Obx(() => HeaderIconButton(
                          icon: Icons.language_rounded,
                          badgeText: prefs.isArabic ? 'EN' : 'ع',
                          tooltip: 'tooltip_toggle_lang'.tr,
                          onTap: prefs.toggleLanguage,
                        )),
                    const SizedBox(width: 7),
                    Obx(() => HeaderIconButton(
                          icon: prefs.isDarkTheme.value
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          tooltip: 'tooltip_toggle_theme'.tr,
                          onTap: prefs.toggleTheme,
                        )),
                    const SizedBox(width: 7),
                    ExportActionButton(
                      endpoint: ApiEndpoints.exportDashboard,
                      baseFileName: 'dashboard_report',
                      captureKey: controller.reportCaptureKey,
                    ),
                    const SizedBox(width: 7),
                    Obx(() => HeaderIconButton(
                          icon: Icons.sync_rounded,
                          tooltip: 'tooltip_sync'.tr,
                          isLoading: controller.isSyncing.value,
                          onTap: controller.syncNow,
                        )),
                    const SizedBox(width: 7),
                    HeaderIconButton(
                      icon: Icons.tune_rounded,
                      tooltip: 'tooltip_settings'.tr,
                      onTap: () => Get.toNamed(AppRoutes.settings),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Capturable Executive Summary & Analytics Snapshot (for full Dashboard PNG export)
                RepaintBoundary(
                  key: controller.reportCaptureKey,
                  child: Container(
                    color: p.background,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2. Hero Financial Summary
                        DashboardHeroCard(
                          data: data,
                          onOpenCustomers: () => shellCtrl.changeTab(2),
                        ),
                        const SizedBox(height: 16),

                        // 3. Low Stock Alert Banner
                        if (data.lowStockCount > 0) ...[
                          InkWell(
                            onTap: controller.openLowStockMaterials,
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: p.warning.withAlpha(p.isDark ? 24 : 20),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: p.warning.withAlpha(110)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: p.warning.withAlpha(35),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.warning_amber_rounded,
                                      color: p.warning,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'low_stock_alert_title'.tr,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                            color: p.warning,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'low_stock_alert_body'.trParams({
                                            'count': '${data.lowStockCount}',
                                          }),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: p.textPrimary.withAlpha(215),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 16,
                                    color: p.warning,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                                                // 3b. Financial Radar Alert Banner
                        Obx(() {
                          final radarCount = radarCtrl.totalAlertsCount;
                          if (radarCount <= 0) return const SizedBox.shrink();
                          final critical = radarCtrl.criticalAlertsCount;
                          final accent = critical > 0 ? p.danger : p.primary;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: InkWell(
                              onTap: controller.openRadar,
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: accent.withAlpha(p.isDark ? 26 : 18),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: accent.withAlpha(115),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: accent.withAlpha(35),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.radar_rounded,
                                        color: accent,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'radar_dashboard_banner_title'.tr,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 14,
                                              color: accent,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'radar_dashboard_banner_body'
                                                .trParams({
                                              'count': '$radarCount',
                                              'critical': '$critical',
                                            }),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color:
                                                  p.textPrimary.withAlpha(215),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 16,
                                      color: accent,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                        // 4. Overview KPI Cards
                        Text(
                          'overview'.tr,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                title: 'total_materials'.tr,
                                value: '${data.totalMaterials}',
                                icon: Icons.inventory_2_rounded,
                                accent: p.primary,
                                onTap: () => shellCtrl.changeTab(1),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                title: 'total_customers'.tr,
                                value: '${data.totalCustomers}',
                                icon: Icons.people_alt_rounded,
                                accent: p.info,
                                onTap: () => shellCtrl.changeTab(2),
                              ),
                            ),
                          ],
                        ),

                        // 5. Visual Analytics Charts Section (each chart also has 1-tap PNG export)
                        if (analytics != null) ...[
                          const SizedBox(height: 22),
                          Text(
                            'analytics_section'.tr,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),

                          AreaLineChartCard(
                            title: 'sales_trend_title'.tr,
                            subtitle: 'sales_trend_subtitle'.tr,
                            exportFileName: 'chart_sales_trend',
                            points: analytics.salesTrend
                                .map((e) => TrendPoint(
                                      label: e.label.length >= 10
                                          ? e.label.substring(5)
                                          : e.label,
                                      value: e.salesTotal,
                                      secondaryValue: e.profitsTotal,
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 12),

                          DonutChartCard(
                            title: 'payment_breakdown_title'.tr,
                            subtitle: 'payment_breakdown_subtitle'.tr,
                            exportFileName: 'chart_payment_methods',
                            slices: List.generate(
                              analytics.paymentMethodBreakdown.length,
                              (i) {
                                final item = analytics.paymentMethodBreakdown[i];
                                final isCredit = item.label.contains('آجل');
                                final label = isCredit
                                    ? 'credit_pay'.tr
                                    : (item.label.contains('نقدي')
                                        ? 'cash'.tr
                                        : item.label);
                                final color = isCredit
                                    ? p.primary
                                    : p.chartPalette[(i + 1) % p.chartPalette.length];
                                return ChartSlice(
                                  label: label,
                                  value: item.value,
                                  color: color,
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),

                          DonutChartCard(
                            title: 'stock_health_title'.tr,
                            subtitle: 'stock_health_subtitle'.tr,
                            centerLabel: 'materials_label'.tr,
                            exportFileName: 'chart_stock_health',
                            slices: [
                              ChartSlice(
                                label:
                                    '${'stock_healthy'.tr} (${analytics.stockHealth.healthyCount})',
                                value: analytics.stockHealth.healthyCount.toDouble(),
                                color: p.success,
                              ),
                              ChartSlice(
                                label:
                                    '${'stock_low'.tr} (${analytics.stockHealth.lowStockCount})',
                                value: analytics.stockHealth.lowStockCount.toDouble(),
                                color: p.primary,
                              ),
                              ChartSlice(
                                label:
                                    '${'stock_out'.tr} (${analytics.stockHealth.outOfStockCount})',
                                value: analytics.stockHealth.outOfStockCount.toDouble(),
                                color: p.danger,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          HorizontalBarChartCard(
                            title: 'top_customers_title'.tr,
                            subtitle: 'top_customers_subtitle'.tr,
                            exportFileName: 'chart_top_customers',
                            items: analytics.topCustomersByBalance
                                .map((c) => BarChartItem(
                                      label: c.name,
                                      value: c.value,
                                      color: c.secondaryValue >= 0
                                          ? p.primary
                                          : p.success,
                                      valueText:
                                          '${AppFormatters.compact(c.value)} (${c.secondaryValue >= 0 ? "debit".tr : "credit".tr})',
                                    ))
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 6. Quick Actions
                Text(
                  'quick_access'.tr,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Obx(() {
                  final pendingSync = stocktakeCtrl.pendingSyncCount;
                  final waiting = stocktakeCtrl.waitingAccountantCount;
                  final totalSess = stocktakeCtrl.sessions.length;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => Get.toNamed(AppRoutes.stocktakes),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: p.primary.withAlpha(110)),
                          boxShadow: [
                            if (!p.isDark)
                              BoxShadow(
                                color: p.shadowColor,
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: p.primary.withAlpha(28),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                Icons.qr_code_scanner_rounded,
                                color: p.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'st_dashboard_card_title'.tr,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    pendingSync > 0
                                        ? 'st_pending_upload_banner'.trParams({
                                            'count': '$pendingSync',
                                          })
                                        : (waiting > 0
                                            ? 'st_dashboard_waiting_sub'
                                                .trParams({'count': '$waiting'})
                                            : 'st_dashboard_card_sub'.tr),
                                    style: TextStyle(
                                      color: pendingSync > 0
                                          ? p.warning
                                          : p.textSecondary,
                                      fontSize: 12,
                                      fontWeight: pendingSync > 0
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (totalSess > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: p.primary.withAlpha(26),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$totalSess',
                                  style: TextStyle(
                                    color: p.primary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: p.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                Obx(() {
                  final cashInHand = fieldSalesCtrl.totalCashInHand;
                  final pendingOrd = fieldSalesCtrl.pendingOrdersCount;
                  final pendingQ = fieldSalesCtrl.pendingQueueCount;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => Get.toNamed(AppRoutes.fieldSales),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: p.success.withAlpha(110)),
                          boxShadow: [
                            if (!p.isDark)
                              BoxShadow(
                                color: p.shadowColor,
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: p.success.withAlpha(28),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                Icons.payments_rounded,
                                color: p.success,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'fs_dashboard_card_title'.tr,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    pendingQ > 0
                                        ? 'fs_pending_queue_banner'.trParams({
                                            'count': '$pendingQ',
                                          })
                                        : (cashInHand > 0 || pendingOrd > 0
                                            ? 'fs_dashboard_card_live'.trParams({
                                                'cash': AppFormatters.compact(
                                                  cashInHand,
                                                ),
                                                'orders': '$pendingOrd',
                                              })
                                            : 'fs_dashboard_card_sub'.tr),
                                    style: TextStyle(
                                      color: pendingQ > 0
                                          ? p.warning
                                          : p.textSecondary,
                                      fontSize: 12,
                                      fontWeight: pendingQ > 0
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: p.success,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                Row(
                  children: [
                    Expanded(
                      child: _QuickActionTile(
                        label: 'nav_materials'.tr,
                        icon: Icons.category_rounded,
                        color: p.primary,
                        onTap: () => shellCtrl.changeTab(1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionTile(
                        label: 'nav_customers'.tr,
                        icon: Icons.groups_rounded,
                        color: p.info,
                        onTap: () => shellCtrl.changeTab(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionTile(
                        label: 'nav_invoices'.tr,
                        icon: Icons.receipt_long_rounded,
                        color: p.success,
                        onTap: () => shellCtrl.changeTab(3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.border),
          boxShadow: [
            if (!p.isDark)
              BoxShadow(
                color: p.shadowColor,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accent.withAlpha(28),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: p.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.border),
          boxShadow: [
            if (!p.isDark)
              BoxShadow(
                color: p.shadowColor,
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withAlpha(24),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
