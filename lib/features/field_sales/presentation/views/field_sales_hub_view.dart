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
import '../../../customers/domain/entities/customer_entities.dart';
import '../../domain/entities/field_sales_entities.dart';
import '../controllers/field_sales_controller.dart';

class FieldSalesHubView extends GetView<FieldSalesController> {
  final bool embeddedInShell;

  const FieldSalesHubView({super.key, this.embeddedInShell = false});

  void _showNewReceiptSheet(BuildContext context) {
    controller.ensureCatalogsLoaded();
    final p = context.palette;

    final selectedCustomer = Rxn<CustomerEntity>();
    final searchQuery = ''.obs;
    final amountCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final currencyCtrl = TextEditingController();
    final paymentMethod = 'نقدي'.obs;

    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.86,
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: p.border, width: 1.2)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                width: 42,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 12),
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: p.success.withAlpha(28),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.payments_rounded,
                        color: p.success,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'fs_new_receipt_title'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(Icons.close_rounded, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
                  children: [
                    // Customer selector
                    Text(
                      'fs_select_customer'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Obx(() {
                      final cust = selectedCustomer.value;
                      if (cust != null) {
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.primary),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cust.customerName,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    Text(
                                      '${'current_balance'.tr}: ${AppFormatters.number(cust.currentBalance)}',
                                      style: TextStyle(
                                        color: cust.currentBalance > 0
                                            ? p.danger
                                            : p.success,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () => selectedCustomer.value = null,
                                child: Text('fs_change_btn'.tr),
                              ),
                            ],
                          ),
                        );
                      }

                      final q = searchQuery.value.trim().toLowerCase();
                      final matches = controller.catalogCustomers
                          .where(
                            (c) =>
                                q.isEmpty ||
                                c.customerName.toLowerCase().contains(q) ||
                                c.mobile.toLowerCase().contains(q) ||
                                c.number.toString().contains(q),
                          )
                          .take(6)
                          .toList();

                      return Column(
                        children: [
                          TextField(
                            style: TextStyle(color: p.textPrimary, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'customers_search_hint'.tr,
                              prefixIcon:
                                  Icon(Icons.search_rounded, color: p.primary),
                            ),
                            onChanged: (v) => searchQuery.value = v,
                          ),
                          const SizedBox(height: 8),
                          ...matches.map(
                            (c) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: InkWell(
                                onTap: () => selectedCustomer.value = c,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.background,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: p.border),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${c.customerName} (#${c.number})',
                                          style: TextStyle(
                                            color: p.textPrimary,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        AppFormatters.number(c.currentBalance),
                                        style: TextStyle(
                                          color: c.currentBalance > 0
                                              ? p.danger
                                              : p.success,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),

                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'fs_amount_label'.tr,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: amountCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  color: p.success,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                                decoration: const InputDecoration(hintText: '0'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'fs_currency_label'.tr,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: currencyCtrl,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration:
                                    const InputDecoration(hintText: '\$ / ل.س'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    Text(
                      'fs_payment_method_label'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Obx(() {
                      final methods = ['نقدي', 'حوالة', 'شيك'];
                      return Row(
                        children: methods.map((m) {
                          final sel = paymentMethod.value == m;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: InkWell(
                                onTap: () => paymentMethod.value = m,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 11),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? p.primary.withAlpha(28)
                                        : p.background,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: sel ? p.primary : p.border,
                                      width: sel ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Text(
                                    m,
                                    style: TextStyle(
                                      color: sel ? p.primary : p.textSecondary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }),
                    const SizedBox(height: 12),

                    TextField(
                      controller: refCtrl,
                      style: TextStyle(color: p.textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'fs_ref_hint'.tr,
                        prefixIcon:
                            Icon(Icons.tag_rounded, color: p.textSecondary),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: notesCtrl,
                      maxLines: 2,
                      style: TextStyle(color: p.textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'fs_receipt_notes_hint'.tr,
                      ),
                    ),
                    const SizedBox(height: 18),

                    Obx(
                      () => SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p.success,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: (selectedCustomer.value == null ||
                                  controller.isSubmitting.value)
                              ? null
                              : () async {
                                  final amt = double.tryParse(
                                        amountCtrl.text.trim(),
                                      ) ??
                                      0.0;
                                  final saved =
                                      await controller.createAndSubmitReceipt(
                                    customer: selectedCustomer.value!,
                                    amount: amt,
                                    paymentMethod: paymentMethod.value,
                                    currencyCode: currencyCtrl.text,
                                    referenceNo: refCtrl.text,
                                    notes: notesCtrl.text,
                                  );
                                  if (saved != null) {
                                    Get.back();
                                    controller.hubTabIndex.value = 1;
                                    _promptShareReceipt(context, saved);
                                  }
                                },
                          icon: const Icon(Icons.check_circle_rounded),
                          label: Text(
                            'fs_save_receipt_btn'.tr,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  void _promptShareReceipt(BuildContext context, CashReceiptEntity receipt) {
    final p = context.palette;
    Get.dialog(
      Dialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: p.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.success.withAlpha(28),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: p.success,
                  size: 38,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'fs_receipt_share_prompt_title'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${receipt.customerName} — ${AppFormatters.currency(receipt.amount, symbol: receipt.currencyCode)}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: p.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Get.back();
                        controller.shareReceiptWithPdf(receipt);
                      },
                      icon: const Icon(Icons.chat_rounded, size: 18),
                      label: Text(
                        'fs_share_whatsapp_btn'.tr,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Get.back(),
                child: Text('action_close'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final roleService = Get.find<AppRoleService>();

    return Scaffold(
      backgroundColor: p.background,
      appBar: embeddedInShell
          ? null
          : AppBar(
              backgroundColor: p.background,
              foregroundColor: p.textPrimary,
              elevation: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'fs_title'.tr,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    'fs_subtitle'.tr,
                    style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                  ),
                ],
              ),
              actions: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Center(
                    child: ExportActionButton(
                      endpoint: ApiEndpoints.exportCustody,
                      baseFileName: 'rep_custody_report',
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12, right: 6),
                  child: Center(
                    child: HeaderIconButton(
                      icon: Icons.refresh_rounded,
                      tooltip: 'tooltip_refresh'.tr,
                      onTap: controller.loadAll,
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: Obx(() {
        final tab = controller.hubTabIndex.value;
        if (tab == 2) return const SizedBox.shrink();
        final isReceipt = tab == 1;
        return FloatingActionButton.extended(
          heroTag: embeddedInShell ? 'fab_field_sales_shell' : 'fab_field_sales_page',
          backgroundColor: isReceipt ? p.success : p.primary,
          foregroundColor: isReceipt ? Colors.white : p.onPrimary,
          onPressed: () {
            if (isReceipt) {
              _showNewReceiptSheet(context);
            } else {
              controller.startNewOrder();
            }
          },
          icon: Icon(
            isReceipt ? Icons.payments_rounded : Icons.add_shopping_cart_rounded,
          ),
          label: Text(
            isReceipt ? 'fs_new_receipt_fab'.tr : 'fs_new_order_fab'.tr,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        );
      }),
      body: SafeArea(
        top: embeddedInShell,
        child: Obx(() {
          final tab = controller.hubTabIndex.value;
          return Column(
            children: [
              if (embeddedInShell)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'fs_title'.tr,
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              '${roleService.activeRoleLabel} • ${roleService.effectiveEmployeeName}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const ExportActionButton(
                        endpoint: ApiEndpoints.exportCustody,
                        baseFileName: 'rep_custody_report',
                      ),
                      const SizedBox(width: 8),
                      HeaderIconButton(
                        icon: Icons.refresh_rounded,
                        tooltip: 'tooltip_refresh'.tr,
                        onTap: controller.loadAll,
                      ),
                      const SizedBox(width: 8),
                      HeaderIconButton(
                        icon: Icons.tune_rounded,
                        tooltip: 'tooltip_settings'.tr,
                        onTap: () => Get.toNamed(AppRoutes.settings),
                      ),
                    ],
                  ),
                ),

              // 1. Custody Summary Strip
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _TopKpi(
                        label: 'fs_kpi_cash_in_hand'.tr,
                        value: AppFormatters.compact(controller.totalCashInHand),
                        color: p.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TopKpi(
                        label: 'fs_kpi_orders'.tr,
                        value: '${controller.orders.length}',
                        color: p.info,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TopKpi(
                        label: 'fs_kpi_receipts'.tr,
                        value: '${controller.receipts.length}',
                        color: p.success,
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Offline Pending Queue Banner
              if (controller.pendingQueueCount > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: p.warning.withAlpha(24),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.warning.withAlpha(115)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.cloud_upload_rounded, color: p.warning),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'fs_pending_queue_banner'.trParams({
                              'count': '${controller.pendingQueueCount}',
                            }),
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: controller.isSyncingQueue.value
                              ? null
                              : controller.syncQueueNow,
                          child: Text(
                            'st_upload_now_btn'.tr,
                            style: TextStyle(
                              color: p.warning,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // 3. 3-Segment Switcher: Orders | Receipts | Custody
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      _SegmentTab(
                        label: 'fs_tab_orders'.tr,
                        selected: tab == 0,
                        onTap: () => controller.hubTabIndex.value = 0,
                      ),
                      _SegmentTab(
                        label: 'fs_tab_receipts'.tr,
                        selected: tab == 1,
                        onTap: () => controller.hubTabIndex.value = 1,
                      ),
                      _SegmentTab(
                        label: 'fs_tab_custody'.tr,
                        selected: tab == 2,
                        onTap: () => controller.hubTabIndex.value = 2,
                      ),
                    ],
                  ),
                ),
              ),

              // 4. Active Tab Content
              Expanded(
                child: RefreshIndicator(
                  color: p.primary,
                  backgroundColor: p.surface,
                  onRefresh: controller.loadAll,
                  child: tab == 0
                      ? _buildOrdersList(p)
                      : (tab == 1
                          ? _buildReceiptsList(p)
                          : _buildCustodyList(p)),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildOrdersList(AppPalette p) {
    if (controller.orders.isEmpty) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: AppEmptyState(
              icon: Icons.shopping_cart_outlined,
              message: 'fs_empty_orders'.tr,
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 90),
      itemCount: controller.orders.length,
      itemBuilder: (_, idx) {
        final o = controller.orders[idx];
        final badge = _orderBadge(o, p);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            onTap: () => controller.openOrder(o),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${o.orderNumber > 0 ? '#${o.orderNumber} • ' : ''}${o.customerName.isEmpty ? 'fs_no_customer'.tr : o.customerName}',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badge.$2.withAlpha(26),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badge.$1,
                          style: TextStyle(
                            color: badge.$2,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${o.repName}  •  ${o.paymentMethod}  •  ${AppFormatters.dateTime(o.updatedAtUtc)}',
                    style: TextStyle(color: p.textSecondary, fontSize: 11.5),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${'fs_items_count'.tr}: ${o.totalItems}',
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        AppFormatters.currency(
                          o.netTotal,
                          symbol: o.currencyCode,
                        ),
                        style: TextStyle(
                          color: p.primary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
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
    );
  }

  Widget _buildReceiptsList(AppPalette p) {
    if (controller.receipts.isEmpty) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: AppEmptyState(
              icon: Icons.payments_outlined,
              message: 'fs_empty_receipts'.tr,
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 90),
      itemCount: controller.receipts.length,
      itemBuilder: (_, idx) {
        final r = controller.receipts[idx];
        final badge = _receiptBadge(r, p);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: r.isSettled ? p.success.withAlpha(90) : p.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${r.receiptNumber > 0 ? '#${r.receiptNumber} • ' : ''}${r.customerName}',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badge.$2.withAlpha(26),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge.$1,
                      style: TextStyle(
                        color: badge.$2,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                '${r.repName}  •  ${r.paymentMethod}${r.referenceNo.isNotEmpty ? ' (${r.referenceNo})' : ''}  •  ${AppFormatters.dateTime(r.createdAtUtc)}',
                style: TextStyle(color: p.textSecondary, fontSize: 11.5),
              ),
              if (r.notes.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  r.notes,
                  style: TextStyle(
                    color: p.textPrimary.withAlpha(210),
                    fontSize: 12.5,
                  ),
                ),
              ],
              if (r.accountantNotes.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  '${'st_accountant_note_prefix'.tr}: ${r.accountantNotes}',
                  style: TextStyle(
                    color: p.info,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    AppFormatters.currency(r.amount, symbol: r.currencyCode),
                    style: TextStyle(
                      color: p.success,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  Obx(() {
                    final busy = controller.sharingItemId.value == r.id;
                    return TextButton.icon(
                      onPressed:
                          busy ? null : () => controller.shareReceiptWithPdf(r),
                      icon: busy
                          ? SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: p.success,
                              ),
                            )
                          : const Icon(
                              Icons.chat_rounded,
                              size: 16,
                              color: Color(0xFF16A34A),
                            ),
                      label: Text(
                        'fs_share_whatsapp_btn'.tr,
                        style: const TextStyle(
                          color: Color(0xFF16A34A),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }),
                  if (!r.isSettled)
                    IconButton(
                      onPressed: () => controller.deleteReceipt(r),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: p.danger,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCustodyList(AppPalette p) {
    if (controller.custodyRows.isEmpty) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: AppEmptyState(
              icon: Icons.account_balance_wallet_outlined,
              message: 'fs_empty_custody'.tr,
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
      itemCount: controller.custodyRows.length,
      itemBuilder: (_, idx) {
        final c = controller.custodyRows[idx];
        final hasCash = c.totalCashInHand > 0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: hasCash ? p.primary.withAlpha(115) : p.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: (hasCash ? p.primary : p.success).withAlpha(26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.badge_rounded,
                      color: hasCash ? p.primary : p.success,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      c.repName,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (hasCash ? p.warning : p.success).withAlpha(26),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      hasCash ? 'fs_custody_active'.tr : 'fs_custody_clear'.tr,
                      style: TextStyle(
                        color: hasCash ? p.warning : p.success,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.background,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'fs_kpi_cash_in_hand'.tr,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          AppFormatters.number(c.totalCashInHand),
                          style: TextStyle(
                            color: hasCash ? p.primary : p.success,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'fs_settled_cash'.tr,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          AppFormatters.number(c.settledAmount),
                          style: TextStyle(
                            color: p.success,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${'fs_custody_pending_rec'.tr}: ${c.pendingReceiptsCount} (${AppFormatters.compact(c.pendingCashAmount)})',
                    style: TextStyle(color: p.textSecondary, fontSize: 11.5),
                  ),
                  Text(
                    '${'fs_tab_orders'.tr}: ${c.pendingOrdersCount + c.approvedOrdersCount} (${AppFormatters.compact(c.pendingOrdersTotal + c.approvedOrdersTotal)})',
                    style: TextStyle(color: p.textSecondary, fontSize: 11.5),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  (String, Color) _orderBadge(SalesOrderEntity o, AppPalette p) {
    if (o.isPendingSync) return ('st_status_pending_sync'.tr, p.warning);
    switch (o.status) {
      case 'APPROVED':
        return ('st_status_approved'.tr, p.success);
      case 'REJECTED':
        return ('st_status_rejected'.tr, p.danger);
      case 'PENDING':
        return ('st_status_waiting'.tr, p.info);
      default:
        return ('st_status_draft'.tr, p.primary);
    }
  }

  (String, Color) _receiptBadge(CashReceiptEntity r, AppPalette p) {
    if (r.isPendingSync) return ('st_status_pending_sync'.tr, p.warning);
    switch (r.status) {
      case 'SETTLED':
        return ('fs_status_settled'.tr, p.success);
      case 'APPROVED':
        return ('fs_status_approved_custody'.tr, p.info);
      case 'REJECTED':
        return ('st_status_rejected'.tr, p.danger);
      default:
        return ('st_status_waiting'.tr, p.warning);
    }
  }
}

class _TopKpi extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _TopKpi({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? p.primary.withAlpha(p.isDark ? 36 : 24) : null,
            borderRadius: BorderRadius.circular(11),
            border: selected ? Border.all(color: p.primary) : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? p.primary : p.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
