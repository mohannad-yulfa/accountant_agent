import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/export_action_button.dart';
import '../../../../core/widgets/header_icon_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/materials_controller.dart';
import 'material_stock_sheet.dart';

class MaterialsView extends GetView<MaterialsController> {
  const MaterialsView({super.key});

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
                          'materials_title'.tr,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'materials_subtitle'.tr,
                          style: TextStyle(fontSize: 12, color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  HeaderIconButton(
                    icon: Icons.qr_code_scanner_rounded,
                    tooltip: 'st_title'.tr,
                    onTap: () => Get.toNamed(AppRoutes.stocktakes),
                  ),
                  const SizedBox(width: 8),
                  ExportActionButton(
                    endpoint: ApiEndpoints.exportMaterials,
                    baseFileName: 'materials_inventory',
                    queryParametersBuilder: () => {
                      'search': controller.searchQuery.value,
                      'lowStockOnly': controller.lowStockOnly.value,
                    },
                  ),
                  const SizedBox(width: 8),
                  HeaderIconButton(
                    icon: Icons.refresh_rounded,
                    tooltip: 'tooltip_refresh'.tr,
                    onTap: controller.fetchMaterials,
                  ),
                ],
              ),
            ),

            // 2. Search Bar & Low Stock Filter
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Obx(() => TextField(
                          controller: controller.searchTextCtrl,
                          style: TextStyle(color: p.textPrimary, fontSize: 14),
                          cursorColor: p.primary,
                          decoration: InputDecoration(
                            hintText: 'materials_search_hint'.tr,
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
                  const SizedBox(width: 8),
                  Obx(() {
                    final selected = controller.lowStockOnly.value;
                    return InkWell(
                      onTap: () => controller.toggleLowStock(!selected),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(
                          color: selected
                              ? p.primary.withAlpha(p.isDark ? 36 : 24)
                              : p.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? p.primary : p.border,
                            width: selected ? 1.4 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 18,
                              color: selected ? p.primary : p.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'low_stock_filter'.tr,
                              style: TextStyle(
                                color: selected ? p.primary : p.textSecondary,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            // 3. Visual Stock Ratio Bar
            Obx(() {
              if (controller.items.isEmpty) return const SizedBox.shrink();
              final total = controller.items.length;
              final healthy = controller.healthyVisibleCount;
              final low = controller.lowStockVisibleCount;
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
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${'stock_healthy'.tr}: $healthy',
                            style: TextStyle(
                              color: p.success,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'materials_shown'.trParams({'count': '$total'}),
                            style:
                                TextStyle(color: p.textSecondary, fontSize: 11.5),
                          ),
                          Text(
                            '${'low_stock_filter'.tr}: $low',
                            style: TextStyle(
                              color: p.danger,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Row(
                          children: [
                            if (healthy > 0)
                              Expanded(
                                flex: healthy,
                                child: Container(height: 6, color: p.success),
                              ),
                            if (low > 0)
                              Expanded(
                                flex: low,
                                child: Container(height: 6, color: p.danger),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            // 4. Materials List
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
                    onRetry: controller.fetchMaterials,
                  );
                }
                if (controller.items.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.inventory_2_outlined,
                    message: 'materials_empty'.tr,
                  );
                }

                return RefreshIndicator(
                  color: p.primary,
                  backgroundColor: p.surface,
                  onRefresh: controller.fetchMaterials,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: controller.items.length,
                    itemBuilder: (_, index) {
                      final m = controller.items[index];
                      final stockColor = m.isLowStock ? p.danger : p.success;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () => Get.bottomSheet(
                            MaterialStockSheet(material: m),
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        m.name,
                                        style: TextStyle(
                                          color: p.textPrimary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: stockColor.withAlpha(26),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            color: stockColor.withAlpha(85)),
                                      ),
                                      child: Text(
                                        '${AppFormatters.number(m.stockQty)} ${m.unit}',
                                        style: TextStyle(
                                          color: stockColor,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${'code_label'.tr}: ${m.code}  •  ${'group_label'.tr}: ${m.groupName}${m.barCode.isNotEmpty ? "  •  ${'barcode_label'.tr}: ${m.barCode}" : ""}',
                                  style: TextStyle(
                                      fontSize: 12, color: p.textSecondary),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: p.background,
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                        color: p.border.withAlpha(140)),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        '${'consumer_price'.tr}: ${AppFormatters.number(m.consumerPrice)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                          color: p.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 18),
                                      Text(
                                        '${'wholesale_price'.tr}: ${AppFormatters.number(m.wholesalePrice)}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: p.textPrimary.withAlpha(215),
                                        ),
                                      ),
                                    ],
                                  ),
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
