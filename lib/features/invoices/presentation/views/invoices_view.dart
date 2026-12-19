import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/export_action_button.dart';
import '../../../../core/widgets/header_icon_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/invoices_controller.dart';

class InvoicesView extends GetView<InvoicesController> {
  const InvoicesView({super.key});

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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'invoices_title'.tr,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'invoices_subtitle'.tr,
                          style: TextStyle(fontSize: 12, color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const ExportActionButton(
                    endpoint: ApiEndpoints.exportInvoices,
                    baseFileName: 'recent_invoices',
                  ),
                  const SizedBox(width: 8),
                  HeaderIconButton(
                    icon: Icons.refresh_rounded,
                    tooltip: 'tooltip_refresh'.tr,
                    onTap: controller.fetchInvoices,
                  ),
                ],
              ),
            ),

            // 2. Visual Cash vs Credit Bar
            Obx(() {
              if (controller.items.isEmpty) return const SizedBox.shrink();
              final cash = controller.cashTotal;
              final credit = controller.creditTotal;
              final total = cash + credit;
              final cashFlex =
                  total > 0 ? (cash / total * 100).round().clamp(1, 99) : 50;
              final creditFlex = 100 - cashFlex;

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
                            '${'cash'.tr}: ${AppFormatters.compact(cash)}',
                            style: TextStyle(
                              color: p.info,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'invoices_count'
                                .trParams({'count': '${controller.items.length}'}),
                            style: TextStyle(
                                color: p.textSecondary, fontSize: 11.5),
                          ),
                          Text(
                            '${'credit_pay'.tr}: ${AppFormatters.compact(credit)}',
                            style: TextStyle(
                              color: p.primary,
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
                            if (cash > 0)
                              Expanded(
                                flex: cashFlex,
                                child: Container(height: 6, color: p.info),
                              ),
                            if (credit > 0)
                              Expanded(
                                flex: creditFlex,
                                child: Container(height: 6, color: p.primary),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            // 3. Invoices List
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
                    onRetry: controller.fetchInvoices,
                  );
                }
                if (controller.items.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.receipt_long_outlined,
                    message: 'invoices_empty'.tr,
                  );
                }

                return RefreshIndicator(
                  color: p.primary,
                  backgroundColor: p.surface,
                  onRefresh: controller.fetchInvoices,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: controller.items.length,
                    itemBuilder: (_, index) {
                      final inv = controller.items[index];
                      final paymentColor =
                          inv.isCreditPayment ? p.primary : p.info;
                      final paymentLabel =
                          inv.isCreditPayment ? 'credit_pay'.tr : 'cash'.tr;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () => Get.toNamed(
                            AppRoutes.invoiceDetails,
                            arguments: inv,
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
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: p.primary.withAlpha(26),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(
                                      color: p.primary.withAlpha(75),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.receipt_long_rounded,
                                    color: p.primary,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${inv.invoiceType} #${inv.invoiceNumber}',
                                        style: TextStyle(
                                          color: p.textPrimary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${inv.customerName}  •  ${AppFormatters.dateOnly(inv.invoiceDate)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: p.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      AppFormatters.currency(
                                        inv.netTotal,
                                        symbol: inv.currencyCode,
                                      ),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: p.primary,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: paymentColor.withAlpha(26),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        paymentLabel,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: paymentColor,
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
