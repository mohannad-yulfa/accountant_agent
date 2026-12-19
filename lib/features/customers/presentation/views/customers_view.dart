import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/config/app_role_service.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/export_action_button.dart';
import '../../../../core/widgets/header_icon_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/customers_controller.dart';

class CustomersView extends GetView<CustomersController> {
  const CustomersView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'customers_title'.tr,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'customers_subtitle'.tr,
                          style: TextStyle(fontSize: 12, color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (Get.find<AppRoleService>().canAccessFieldSales) ...[
                    HeaderIconButton(
                      icon: Icons.payments_rounded,
                      tooltip: 'fs_title'.tr,
                      onTap: () => Get.toNamed(AppRoutes.fieldSales),
                    ),
                    const SizedBox(width: 8),
                  ],
                  ExportActionButton(
                    endpoint: ApiEndpoints.exportCustomers,
                    baseFileName: 'customers_balances',
                    queryParametersBuilder: () =>
                        {'search': controller.searchQuery.value},
                  ),
                  const SizedBox(width: 8),
                  HeaderIconButton(
                    icon: Icons.refresh_rounded,
                    tooltip: 'tooltip_refresh'.tr,
                    onTap: controller.fetchCustomers,
                  ),
                ],
              ),
            ),

            // 2. Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Obx(() => TextField(
                    controller: controller.searchTextCtrl,
                    style: TextStyle(color: p.textPrimary, fontSize: 14),
                    cursorColor: p.primary,
                    decoration: InputDecoration(
                      hintText: 'customers_search_hint'.tr,
                      prefixIcon: Icon(Icons.search_rounded, color: p.primary),
                      suffixIcon: controller.searchQuery.value.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.close_rounded,
                                  size: 18, color: p.textSecondary),
                              onPressed: controller.clearSearch,
                            )
                          : null,
                    ),
                    onChanged: (v) => controller.searchQuery.value = v,
                  )),
            ),

            // 3. Visual Debit vs Credit Summary Strip
            Obx(() {
              if (controller.items.isEmpty) return const SizedBox.shrink();
              final deb = controller.totalDebits;
              final crd = controller.totalCredits;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${'debit_us'.tr}: ${AppFormatters.compact(deb)}',
                        style: TextStyle(
                          color: p.danger,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'customers_count'
                            .trParams({'count': '${controller.items.length}'}),
                        style:
                            TextStyle(color: p.textSecondary, fontSize: 11.5),
                      ),
                      Text(
                        '${'credit_them'.tr}: ${AppFormatters.compact(crd)}',
                        style: TextStyle(
                          color: p.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            // 4. Customers List
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.items.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(color: p.primary),
                  );
                }
                if (controller.errorMessage.value.isNotEmpty) {
                  return AppErrorCard(
                    message: controller.errorMessage.value,
                    onRetry: controller.fetchCustomers,
                  );
                }
                if (controller.items.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.people_outline_rounded,
                    message: 'customers_empty'.tr,
                  );
                }

                return RefreshIndicator(
                  color: p.primary,
                  backgroundColor: p.surface,
                  onRefresh: controller.fetchCustomers,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: controller.items.length,
                    itemBuilder: (_, index) {
                      final c = controller.items[index];
                      final balanceColor = c.currentBalance > 0
                          ? p.danger
                          : (c.currentBalance < 0
                              ? p.success
                              : p.textSecondary);
                      final balanceHint = c.currentBalance > 0
                          ? 'debit'.tr
                          : (c.currentBalance < 0
                              ? 'credit'.tr
                              : 'balanced'.tr);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () => Get.toNamed(
                            AppRoutes.customerStatement,
                            arguments: c,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(18),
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
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: p.primary.withAlpha(26),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(
                                      color: p.primary.withAlpha(85),
                                    ),
                                  ),
                                  child: Text(
                                    c.customerName.isNotEmpty
                                        ? c.customerName[0]
                                        : '#',
                                    style: TextStyle(
                                      color: p.primary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.customerName,
                                        style: TextStyle(
                                          color: p.textPrimary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${'number_label'.tr} #${c.number}  •  ${c.primaryPhone}',
                                        style: TextStyle(
                                          color: p.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      AppFormatters.number(
                                          c.currentBalance.abs()),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: balanceColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: balanceColor.withAlpha(26),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        balanceHint,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: balanceColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
