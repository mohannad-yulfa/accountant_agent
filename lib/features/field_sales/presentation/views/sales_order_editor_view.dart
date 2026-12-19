import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/export_action_button.dart';
import '../../../../core/widgets/header_icon_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../materials/domain/entities/material_entities.dart';
import '../../domain/entities/field_sales_entities.dart';
import '../controllers/field_sales_controller.dart';

class SalesOrderEditorView extends GetView<FieldSalesController> {
  const SalesOrderEditorView({super.key});

  void _pickCustomerSheet(BuildContext context) {
    final p = context.palette;
    final query = ''.obs;

    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.78,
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
                margin: const EdgeInsets.only(top: 10, bottom: 10),
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'fs_select_customer'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 16.5,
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  autofocus: true,
                  style: TextStyle(color: p.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'customers_search_hint'.tr,
                    prefixIcon: Icon(Icons.search_rounded, color: p.primary),
                  ),
                  onChanged: (v) => query.value = v,
                ),
              ),
              Expanded(
                child: Obx(() {
                  final q = query.value.trim().toLowerCase();
                  final list = controller.catalogCustomers
                      .where(
                        (c) =>
                            q.isEmpty ||
                            c.customerName.toLowerCase().contains(q) ||
                            c.mobile.toLowerCase().contains(q) ||
                            c.number.toString().contains(q),
                      )
                      .toList();

                  if (list.isEmpty) {
                    return AppEmptyState(
                      icon: Icons.people_outline_rounded,
                      message: 'customers_empty'.tr,
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final c = list[idx];
                      return InkWell(
                        onTap: () {
                          Get.back();
                          controller.setActiveOrderCustomer(c);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.customerName,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    Text(
                                      '#${c.number}  •  ${c.primaryPhone}',
                                      style: TextStyle(
                                        color: p.textSecondary,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                AppFormatters.number(c.currentBalance),
                                style: TextStyle(
                                  color: c.currentBalance > 0
                                      ? p.danger
                                      : p.success,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  void _pickMaterialSheet(BuildContext context) {
    final p = context.palette;
    final query = ''.obs;

    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.80,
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
                margin: const EdgeInsets.only(top: 10, bottom: 10),
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'fs_add_item_title'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Obx(
                      () => TextButton(
                        onPressed: () => controller.useWholesalePrices.value =
                            !controller.useWholesalePrices.value,
                        child: Text(
                          controller.useWholesalePrices.value
                              ? 'wholesale_price'.tr
                              : 'consumer_price'.tr,
                          style: TextStyle(
                            color: p.primary,
                            fontWeight: FontWeight.w900,
                          ),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  autofocus: true,
                  style: TextStyle(color: p.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'materials_search_hint'.tr,
                    prefixIcon: Icon(Icons.search_rounded, color: p.primary),
                  ),
                  onChanged: (v) => query.value = v,
                ),
              ),
              Expanded(
                child: Obx(() {
                  final q = query.value.trim().toLowerCase();
                  final wholesale = controller.useWholesalePrices.value;
                  final list = controller.catalogMaterials
                      .where(
                        (m) =>
                            q.isEmpty ||
                            m.name.toLowerCase().contains(q) ||
                            m.code.toLowerCase().contains(q) ||
                            m.barCode.toLowerCase().contains(q),
                      )
                      .toList();

                  if (list.isEmpty) {
                    return AppEmptyState(
                      icon: Icons.inventory_2_outlined,
                      message: 'materials_empty'.tr,
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final m = list[idx];
                      final price = wholesale && m.wholesalePrice > 0
                          ? m.wholesalePrice
                          : m.consumerPrice;
                      final stockColor = m.stockQty <= 0 ? p.danger : p.success;

                      return InkWell(
                        onTap: () {
                          Get.back();
                          _editItemDialog(context, material: m, defaultPrice: price);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.name,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    Text(
                                      '${m.code} • ${AppFormatters.number(price)}',
                                      style: TextStyle(
                                        color: p.primary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: stockColor.withAlpha(24),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${AppFormatters.number(m.stockQty)} ${m.unit}',
                                  style: TextStyle(
                                    color: stockColor,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  void _editItemDialog(
    BuildContext context, {
    MaterialEntity? material,
    double? defaultPrice,
    SalesOrderItemEntity? existing,
  }) {
    final p = context.palette;
    final name = existing?.materialName ?? material?.name ?? '';
    final qtyCtrl = TextEditingController(
      text: existing != null ? AppFormatters.number(existing.qty) : '1',
    );
    final priceCtrl = TextEditingController(
      text: (existing?.unitPrice ?? defaultPrice ?? 0.0).toString(),
    );
    final discCtrl = TextEditingController(
      text: (existing?.discount ?? 0.0).toString(),
    );
    final noteCtrl = TextEditingController(text: existing?.notes ?? '');

    Get.dialog(
      Dialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('qty_label'.tr,
                            style: TextStyle(color: p.textSecondary, fontSize: 12)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: qtyCtrl,
                          autofocus: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            color: p.primary,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('price_label'.tr,
                            style: TextStyle(color: p.textSecondary, fontSize: 12)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: priceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: discCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textDirection: TextDirection.ltr,
                style: TextStyle(color: p.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'discount_label'.tr,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                style: TextStyle(color: p.textPrimary, fontSize: 13.5),
                decoration: InputDecoration(hintText: 'st_field_notes'.tr),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      child: Text('action_close'.tr),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final q = double.tryParse(qtyCtrl.text.trim()) ?? 1.0;
                        final pr =
                            double.tryParse(priceCtrl.text.trim()) ?? 0.0;
                        final dc =
                            double.tryParse(discCtrl.text.trim()) ?? 0.0;
                        Get.back();
                        if (existing != null) {
                          controller.updateExistingOrderItem(
                            existing.materialGuid,
                            qty: q,
                            unitPrice: pr,
                            discount: dc,
                            notes: noteCtrl.text,
                          );
                        } else if (material != null) {
                          controller.addOrUpdateOrderItem(
                            material,
                            qty: q,
                            unitPrice: pr,
                            discount: dc,
                            notes: noteCtrl.text,
                          );
                        }
                      },
                      icon: const Icon(Icons.check_rounded, size: 19),
                      label: Text('st_save_qty_btn'.tr),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editNotesDialog(BuildContext context, SalesOrderEntity order) {
    final p = context.palette;
    final ctrl = TextEditingController(text: order.notes);
    Get.dialog(
      AlertDialog(
        backgroundColor: p.surface,
        title: Text('st_field_notes'.tr,
            style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          style: TextStyle(color: p.textPrimary),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('action_close'.tr)),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.setActiveOrderMeta(notes: ctrl.text);
            },
            child: Text('st_save_qty_btn'.tr),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Obx(() {
      final order = controller.activeOrder.value;
      if (order == null) {
        return Scaffold(
          backgroundColor: p.background,
          appBar: AppBar(title: Text('fs_tab_orders'.tr)),
          body: AppEmptyState(
            icon: Icons.shopping_cart_outlined,
            message: 'fs_empty_orders'.tr,
          ),
        );
      }

      final editable = order.isEditable;

      return Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(
          backgroundColor: p.background,
          foregroundColor: p.textPrimary,
          elevation: 0,
          title: Text(
            order.orderNumber > 0
                ? '${'fs_order_label'.tr} #${order.orderNumber}'
                : 'fs_new_order_fab'.tr,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                child: HeaderIconButton(
                  icon: Icons.chat_rounded,
                  iconColor: const Color(0xFF16A34A),
                  tooltip: 'fs_share_whatsapp_btn'.tr,
                  onTap: () => controller.shareOrderText(order),
                ),
              ),
            ),
            if (order.isSynced)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Center(
                  child: ExportActionButton(
                    endpoint: ApiEndpoints.exportSalesOrder(order.id),
                    baseFileName: 'sales_order_${order.orderNumber}',
                    captureKey: controller.orderCaptureKey,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 4),
              child: Center(
                child: HeaderIconButton(
                  icon: Icons.delete_outline_rounded,
                  iconColor: p.danger,
                  tooltip: 'st_delete_btn'.tr,
                  onTap: () => controller.deleteOrder(order),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: editable
            ? SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(top: BorderSide(color: p.border)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                          onPressed: () => _pickMaterialSheet(context),
                          icon: Icon(Icons.add_box_rounded, color: p.primary),
                          label: Text(
                            'st_add_from_list'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p.primary,
                            foregroundColor: p.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                          onPressed: controller.isSubmitting.value
                              ? null
                              : controller.submitActiveOrder,
                          icon: controller.isSubmitting.value
                              ? SizedBox(
                                  width: 17,
                                  height: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: p.onPrimary,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 19),
                          label: Text(
                            'st_submit_to_inbox'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : null,
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
          children: [
            RepaintBoundary(
              key: controller.orderCaptureKey,
              child: Container(
                color: p.background,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Order Summary Hero
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: p.heroGradient,
                        ),
                        border: Border.all(color: p.primary.withAlpha(80)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: editable
                                ? () => _pickCustomerSheet(context)
                                : null,
                            borderRadius: BorderRadius.circular(12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'fs_customer_label'.tr,
                                        style: TextStyle(
                                          color: p.heroSubtext,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                      Text(
                                        order.customerName.isEmpty
                                            ? 'fs_tap_select_customer'.tr
                                            : order.customerName,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (editable)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(32),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'fs_change_btn'.tr,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: p.heroPanelBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: p.heroPanelBorder),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'net_total'.tr,
                                      style: TextStyle(
                                        color: p.heroSubtext,
                                        fontSize: 11,
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.currency(
                                        order.netTotal,
                                        symbol: order.currencyCode,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${'discount_label'.tr}: ${AppFormatters.number(order.totalDiscount)}',
                                      style: TextStyle(
                                        color: p.heroSubtext,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                    Text(
                                      '${'fs_items_count'.tr}: ${order.items.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. Payment Method & Notes Row
                    if (editable)
                      Row(
                        children: [
                          Expanded(
                            child: _QuickToggle(
                              label: 'cash'.tr,
                              selected: order.paymentMethod == 'نقدي',
                              onTap: () => controller.setActiveOrderMeta(
                                paymentMethod: 'نقدي',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _QuickToggle(
                              label: 'credit_pay'.tr,
                              selected: order.paymentMethod == 'آجل',
                              onTap: () => controller.setActiveOrderMeta(
                                paymentMethod: 'آجل',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _editNotesDialog(context, order),
                              icon: Icon(
                                Icons.edit_note_rounded,
                                size: 18,
                                color: p.primary,
                              ),
                              label: Text(
                                'st_field_notes'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ),

                    if (order.notes.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.border),
                        ),
                        child: Text(
                          '📝 ${order.notes}',
                          style: TextStyle(color: p.textSecondary, fontSize: 12.5),
                        ),
                      ),
                    ],

                    if (order.accountantNotes.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: p.info.withAlpha(22),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.info.withAlpha(110)),
                        ),
                        child: Text(
                          '${'st_accountant_note_prefix'.tr}: ${order.accountantNotes}',
                          style: TextStyle(
                            color: p.info,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 14),

                    // 3. Order Items
                    if (order.items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        child: AppEmptyState(
                          icon: Icons.add_shopping_cart_rounded,
                          message: 'fs_empty_order_items_hint'.tr,
                        ),
                      )
                    else
                      ...order.items.map(
                        (it) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: p.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      it.materialName,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.number(it.lineTotal),
                                    style: TextStyle(
                                      color: p.primary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${AppFormatters.number(it.qty)} ${it.unit}  ×  ${AppFormatters.number(it.unitPrice)}${it.discount > 0 ? '  (-${AppFormatters.number(it.discount)})' : ''}',
                                      style: TextStyle(
                                        color: p.textSecondary,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  if (editable) ...[
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(4),
                                      onPressed: () =>
                                          controller.adjustOrderItemQty(
                                        it.materialGuid,
                                        -1,
                                      ),
                                      icon: Icon(
                                        Icons.remove_circle_outline_rounded,
                                        size: 20,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(4),
                                      onPressed: () => _editItemDialog(
                                        context,
                                        existing: it,
                                      ),
                                      icon: Icon(
                                        Icons.edit_rounded,
                                        size: 19,
                                        color: p.primary,
                                      ),
                                    ),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(4),
                                      onPressed: () =>
                                          controller.adjustOrderItemQty(
                                        it.materialGuid,
                                        1,
                                      ),
                                      icon: Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 20,
                                        color: p.success,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _QuickToggle extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _QuickToggle({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.primary.withAlpha(28) : p.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? p.primary : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? p.primary : p.textSecondary,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}
