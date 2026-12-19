import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/config/app_role_service.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/offline_status_banner.dart';
import '../../../customers/presentation/views/customers_view.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../dashboard/presentation/views/dashboard_view.dart';
import '../../../field_sales/presentation/controllers/field_sales_controller.dart';
import '../../../field_sales/presentation/views/field_sales_hub_view.dart';
import '../../../invoices/presentation/views/invoices_view.dart';
import '../../../materials/presentation/views/materials_view.dart';
import '../../../radar/presentation/controllers/radar_controller.dart';
import '../../../radar/presentation/views/radar_view.dart';
import '../../../stocktake/presentation/controllers/stocktake_controller.dart';
import '../../../stocktake/presentation/views/stocktake_list_view.dart';
import '../controllers/main_shell_controller.dart';

class MainShellView extends GetView<MainShellController> {
  const MainShellView({super.key});

  List<_RoleTab> _tabsForRole(AppRole role, int radarAlerts, int pendingFs, int pendingSt) {
    switch (role) {
      case AppRole.storekeeper:
        return [
          _RoleTab(
            labelKey: 'nav_stocktake',
            icon: Icons.qr_code_scanner_outlined,
            activeIcon: Icons.qr_code_scanner_rounded,
            page: const StocktakeListView(embeddedInShell: true),
            badgeCount: pendingSt,
          ),
          const _RoleTab(
            labelKey: 'nav_materials',
            icon: Icons.inventory_2_outlined,
            activeIcon: Icons.inventory_2_rounded,
            page: MaterialsView(),
          ),
        ];

      case AppRole.salesRep:
        return [
          _RoleTab(
            labelKey: 'nav_field_sales',
            icon: Icons.work_outline_rounded,
            activeIcon: Icons.work_rounded,
            page: const FieldSalesHubView(embeddedInShell: true),
            badgeCount: pendingFs,
          ),
          const _RoleTab(
            labelKey: 'nav_customers',
            icon: Icons.people_outline_rounded,
            activeIcon: Icons.people_rounded,
            page: CustomersView(),
          ),
          const _RoleTab(
            labelKey: 'nav_materials',
            icon: Icons.inventory_2_outlined,
            activeIcon: Icons.inventory_2_rounded,
            page: MaterialsView(),
          ),
        ];

      case AppRole.manager:
        return [
          const _RoleTab(
            labelKey: 'nav_dashboard',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard_rounded,
            page: DashboardView(),
          ),
          const _RoleTab(
            labelKey: 'nav_materials',
            icon: Icons.inventory_2_outlined,
            activeIcon: Icons.inventory_2_rounded,
            page: MaterialsView(),
          ),
          const _RoleTab(
            labelKey: 'nav_customers',
            icon: Icons.people_outline_rounded,
            activeIcon: Icons.people_rounded,
            page: CustomersView(),
          ),
          const _RoleTab(
            labelKey: 'nav_invoices',
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
            page: InvoicesView(),
          ),
          _RoleTab(
            labelKey: 'nav_radar',
            icon: Icons.radar_outlined,
            activeIcon: Icons.radar_rounded,
            page: const RadarView(),
            badgeCount: radarAlerts,
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final roleService = Get.find<AppRoleService>();
    final radarCtrl = Get.find<RadarController>();
    final fsCtrl = Get.find<FieldSalesController>();
    final stCtrl = Get.find<StocktakeController>();

    return Obx(() {
      final role = roleService.activeRole.value;
      final tabs = _tabsForRole(
        role,
        radarCtrl.totalAlertsCount,
        fsCtrl.pendingQueueCount,
        stCtrl.pendingSyncCount,
      );

      final rawIndex = controller.currentIndex.value;
      final selectedIndex = rawIndex >= tabs.length ? 0 : rawIndex;

      return Scaffold(
        backgroundColor: p.background,
        body: Column(
          children: [
            OfflineStatusBanner(
              onRetry: () => Get.find<DashboardController>().refreshAllTabs(),
            ),
            Expanded(
              child: IndexedStack(
                index: selectedIndex,
                children: tabs.map((t) => t.page).toList(),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: p.border, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: p.shadowColor,
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(tabs.length, (index) {
                  final item = tabs[index];
                  final isSelected = selectedIndex == index;
                  final showBadge = item.badgeCount > 0;

                  return Expanded(
                    flex: isSelected ? 2 : 1,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => controller.changeTab(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? p.primary.withAlpha(p.isDark ? 36 : 24)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected
                                ? p.primary.withAlpha(p.isDark ? 120 : 95)
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Icon(
                                  isSelected ? item.activeIcon : item.icon,
                                  size: 22,
                                  color: isSelected
                                      ? p.primary
                                      : (showBadge
                                          ? p.danger
                                          : p.textSecondary),
                                ),
                                if (showBadge)
                                  Positioned(
                                    top: -5,
                                    right: -7,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.danger,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 15,
                                        minHeight: 15,
                                      ),
                                      child: Text(
                                        item.badgeCount > 99
                                            ? '99+'
                                            : '${item.badgeCount}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  item.labelKey.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _RoleTab {
  final String labelKey;
  final IconData icon;
  final IconData activeIcon;
  final Widget page;
  final int badgeCount;

  const _RoleTab({
    required this.labelKey,
    required this.icon,
    required this.activeIcon,
    required this.page,
    this.badgeCount = 0,
  });
}
