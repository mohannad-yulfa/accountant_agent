import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/export_action_button.dart';
import '../../../../core/widgets/header_icon_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../export/presentation/controllers/export_controller.dart';
import '../../../materials/domain/entities/material_entities.dart';
import '../../domain/entities/stocktake_entities.dart';
import '../controllers/stocktake_controller.dart';

class StocktakeSessionView extends StatefulWidget {
  const StocktakeSessionView({super.key});

  @override
  State<StocktakeSessionView> createState() => _StocktakeSessionViewState();
}

class _StocktakeSessionViewState extends State<StocktakeSessionView> {
  final TextEditingController _scanCtrl = TextEditingController();
  final FocusNode _scanFocus = FocusNode();

  StocktakeController get controller => Get.find<StocktakeController>();

  @override
  void dispose() {
    _scanCtrl.dispose();
    _scanFocus.dispose();
    super.dispose();
  }

  Future<void> _openCameraScanner() async {
    final supportsCamera =
        Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
    if (!supportsCamera) {
      AppSnackbar.show(
        title: 'st_cam_desktop_title'.tr,
        message: 'st_cam_desktop_body'.tr,
        isWarning: true,
      );
      _scanFocus.requestFocus();
      return;
    }

    if (controller.catalogMaterials.isEmpty) {
      await controller.ensureCatalogLoaded();
    }

    final result = await Get.toNamed(
      AppRoutes.barcodeScanner,
      arguments: {'continuous': controller.rapidIncrementMode.value},
    );

    if (result is String && result.trim().isNotEmpty) {
      await _handleScanSubmit(result.trim());
    }
  }

  Future<void> _handleScanSubmit(String raw) async {
    final q = raw.trim();
    if (q.isEmpty) return;

    if (controller.catalogMaterials.isEmpty) {
      await controller.ensureCatalogLoaded();
    }

    final matches = controller.findCatalogMatches(q);
    _scanCtrl.clear();

    if (matches.isEmpty) {
      AppSnackbar.show(
        title: 'st_not_found_title'.tr,
        message: 'st_not_found_body'.trParams({'code': q}),
        isWarning: true,
      );
      _scanFocus.requestFocus();
      return;
    }

    if (matches.length == 1) {
      final mat = matches.first;
      if (controller.rapidIncrementMode.value) {
        await controller.addOrIncrementScannedMaterial(mat);
        _scanFocus.requestFocus();
      } else {
        _openQuantityDialog(material: mat);
      }
      return;
    }

    _openMaterialPickerSheet(initialQuery: q);
  }

  void _openMaterialPickerSheet({String initialQuery = ''}) {
    final p = context.palette;
    final searchCtrl = TextEditingController(text: initialQuery);
    final query = initialQuery.obs;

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
                margin: const EdgeInsets.only(top: 10, bottom: 12),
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
                        'st_pick_material_title'.tr,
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
                  controller: searchCtrl,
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
                  final list = controller.findCatalogMatches(query.value);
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
                      return InkWell(
                        onTap: () {
                          Get.back();
                          if (controller.rapidIncrementMode.value) {
                            controller.addOrIncrementScannedMaterial(m);
                          } else {
                            _openQuantityDialog(material: m);
                          }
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
                                    const SizedBox(height: 3),
                                    Text(
                                      '${'code_label'.tr}: ${m.code}${m.barCode.isNotEmpty ? ' • ${m.barCode}' : ''}',
                                      style: TextStyle(
                                        color: p.textSecondary,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: p.primary.withAlpha(24),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  '${AppFormatters.number(m.stockQty)} ${m.unit}',
                                  style: TextStyle(
                                    color: p.primary,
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

  void _openQuantityDialog({
    MaterialEntity? material,
    StocktakeItemEntity? existingItem,
  }) {
    final p = context.palette;
    final name = existingItem?.materialName ?? material?.name ?? '';
    final unit = existingItem?.unit ?? material?.unit ?? '';
    final sysQty = existingItem?.systemQty ?? material?.stockQty ?? 0.0;
    final initActual = existingItem?.actualQty ?? sysQty;

    final qtyCtrl = TextEditingController(
      text: initActual % 1 == 0
          ? initActual.toInt().toString()
          : initActual.toString(),
    );
    final noteCtrl = TextEditingController(text: existingItem?.notes ?? '');

    Get.dialog(
      Dialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border),
        ),
        child: Padding(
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
              const SizedBox(height: 4),
              Text(
                '${'st_system_qty'.tr}: ${AppFormatters.number(sysQty)} $unit',
                style: TextStyle(color: p.textSecondary, fontSize: 12.5),
              ),
              const SizedBox(height: 14),
              Text(
                'st_actual_qty_input'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: qtyCtrl,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: p.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                style: TextStyle(color: p.textPrimary, fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'st_item_note_hint'.tr,
                ),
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
                        final parsed =
                            double.tryParse(qtyCtrl.text.trim()) ?? 0.0;
                        Get.back();
                        if (existingItem != null) {
                          controller.updateItemQty(
                            existingItem.materialGuid,
                            parsed,
                            notes: noteCtrl.text.trim(),
                          );
                        } else if (material != null) {
                          controller.addOrIncrementScannedMaterial(
                            material,
                            explicitQty: parsed,
                            notes: noteCtrl.text.trim(),
                          );
                        }
                      },
                      icon: const Icon(Icons.check_rounded, size: 19),
                      label: Text(
                        'st_save_qty_btn'.tr,
                        style: const TextStyle(fontWeight: FontWeight.w800),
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
  }

  void _confirmDelete(StocktakeSessionEntity session) {
    final p = context.palette;
    Get.dialog(
      AlertDialog(
        backgroundColor: p.surface,
        title: Text(
          'st_delete_confirm_title'.tr,
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'st_delete_confirm_body'.tr,
          style: TextStyle(color: p.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('action_close'.tr),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: p.danger),
            onPressed: () {
              Get.back();
              controller.deleteSession(session);
            },
            child: Text(
              'st_delete_btn'.tr,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Obx(() {
      final session = controller.activeSession.value;
      if (session == null) {
        return Scaffold(
          backgroundColor: p.background,
          appBar: AppBar(title: Text('st_title'.tr)),
          body: AppEmptyState(
            icon: Icons.inventory_rounded,
            message: 'st_empty_sessions'.tr,
          ),
        );
      }

      final editable = session.isEditable;
      final items = controller.filteredActiveItems;
      final filter = controller.itemFilter.value;

      return Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(
          backgroundColor: p.background,
          foregroundColor: p.textPrimary,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16.5,
                ),
              ),
              Text(
                '${session.warehouseName}  •  ${session.createdBy}',
                style: TextStyle(fontSize: 11.5, color: p.textSecondary),
              ),
            ],
          ),
          actions: [
            if (session.isSynced)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Center(
                  child: ExportActionButton(
                    endpoint: ApiEndpoints.exportStocktake(session.id),
                    baseFileName: 'stocktake_${session.id}',
                    captureKey: controller.sessionCaptureKey,
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Center(
                  child: HeaderIconButton(
                    icon: Icons.image_outlined,
                    tooltip: 'export_png'.tr,
                    onTap: () => Get.find<ExportController>().exportWidgetAsPng(
                      captureKey: controller.sessionCaptureKey,
                      baseFileName: 'stocktake_${session.id}',
                    ),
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
                  onTap: () => _confirmDelete(session),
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
                          onPressed: () => _openMaterialPickerSheet(),
                          icon: Icon(
                            Icons.playlist_add_rounded,
                            color: p.primary,
                            size: 20,
                          ),
                          label: Text(
                            'st_add_from_list'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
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
                              : controller.submitActiveSession,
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
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13.5,
                            ),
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
            // 1. Rapid Barcode / USB Scanner Input Bar (when editable)
            if (editable) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.primary.withAlpha(110)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _scanCtrl,
                            focusNode: _scanFocus,
                            textInputAction: TextInputAction.search,
                            onSubmitted: _handleScanSubmit,
                            style: TextStyle(color: p.textPrimary, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'st_scan_hint'.tr,
                              prefixIcon: Icon(
                                Icons.qr_code_scanner_rounded,
                                color: p.primary,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    _handleScanSubmit(_scanCtrl.text),
                                icon: Icon(
                                  Icons.add_circle_rounded,
                                  color: p.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Tooltip(
                          message: 'st_cam_open_tooltip'.tr,
                          child: InkWell(
                            onTap: _openCameraScanner,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              height: 50,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: p.primary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.camera_alt_rounded,
                                    color: p.onPrimary,
                                    size: 21,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'st_cam_btn'.tr,
                                    style: TextStyle(
                                      color: p.onPrimary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Switch(
                              value: controller.rapidIncrementMode.value,
                              activeColor: p.primary,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              onChanged: (v) =>
                                  controller.rapidIncrementMode.value = v,
                            ),
                            Text(
                              controller.rapidIncrementMode.value
                                  ? 'st_mode_rapid'.tr
                                  : 'st_mode_manual_qty'.tr,
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: () => _openMaterialPickerSheet(),
                          icon: Icon(Icons.search_rounded,
                              size: 16, color: p.primary),
                          label: Text(
                            'st_browse_catalog'.tr,
                            style: TextStyle(
                              color: p.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (controller.lastScannedFeedback.value.isNotEmpty)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: p.success.withAlpha(24),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '✓ ${controller.lastScannedFeedback.value}',
                          style: TextStyle(
                            color: p.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // 2. Accountant Review Note Banner (if reviewed)
            if (session.accountantNotes.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(13),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: (session.status == 'APPROVED' ? p.success : p.danger)
                      .withAlpha(22),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color:
                        (session.status == 'APPROVED' ? p.success : p.danger)
                            .withAlpha(110),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      session.status == 'APPROVED'
                          ? Icons.check_circle_rounded
                          : Icons.info_rounded,
                      color:
                          session.status == 'APPROVED' ? p.success : p.danger,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${'st_accountant_note_prefix'.tr}: ${session.accountantNotes}',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // 3. Capturable Variance Summary + Items
            RepaintBoundary(
              key: controller.sessionCaptureKey,
              child: Container(
                color: p.background,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Live Variance Hero
                    _VarianceHeroCard(session: session),
                    const SizedBox(height: 12),

                    // Filter Pills
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterPill(
                            label: '${'radar_filter_all'.tr} (${session.items.length})',
                            selected: filter == 0,
                            accent: p.primary,
                            onTap: () => controller.itemFilter.value = 0,
                          ),
                          const SizedBox(width: 8),
                          _FilterPill(
                            label:
                                '${'st_filter_discrepancies'.tr} (${session.discrepancyItems})',
                            selected: filter == 1,
                            accent: p.warning,
                            onTap: () => controller.itemFilter.value = 1,
                          ),
                          const SizedBox(width: 8),
                          _FilterPill(
                            label: 'st_filter_shortage'.tr,
                            selected: filter == 2,
                            accent: p.danger,
                            onTap: () => controller.itemFilter.value = 2,
                          ),
                          const SizedBox(width: 8),
                          _FilterPill(
                            label: 'st_filter_surplus'.tr,
                            selected: filter == 3,
                            accent: p.success,
                            onTap: () => controller.itemFilter.value = 3,
                          ),
                          const SizedBox(width: 8),
                          _FilterPill(
                            label: 'st_filter_matched'.tr,
                            selected: filter == 4,
                            accent: p.info,
                            onTap: () => controller.itemFilter.value = 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: AppEmptyState(
                          icon: Icons.qr_code_2_rounded,
                          message: session.items.isEmpty
                              ? 'st_empty_items_hint'.tr
                              : 'radar_category_empty'.tr,
                        ),
                      )
                    else
                      ...items.map(
                        (it) => _StocktakeItemCard(
                          item: it,
                          editable: editable,
                          onDecrement: () =>
                              controller.adjustItemQty(it.materialGuid, -1),
                          onIncrement: () =>
                              controller.adjustItemQty(it.materialGuid, 1),
                          onEditTap: () =>
                              _openQuantityDialog(existingItem: it),
                          onDelete: () =>
                              controller.removeItem(it.materialGuid),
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

class _VarianceHeroCard extends StatelessWidget {
  final StocktakeSessionEntity session;

  const _VarianceHeroCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final net = session.netVarianceValue;

    return Container(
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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'st_net_variance'.tr,
                    style: TextStyle(
                      color: p.heroSubtext,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${net > 0 ? '+' : ''}${AppFormatters.number(net)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: p.heroPanelBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.heroPanelBorder),
                ),
                child: Text(
                  '${'st_discrepancies_label'.tr}: ${session.discrepancyItems} / ${session.totalItems}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                      'st_shortage_value'.tr,
                      style: TextStyle(color: p.heroSubtext, fontSize: 11),
                    ),
                    Text(
                      '-${AppFormatters.number(session.shortageValue)}',
                      style: TextStyle(
                        color: p.danger,
                        fontWeight: FontWeight.w900,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'st_surplus_value'.tr,
                      style: TextStyle(color: p.heroSubtext, fontSize: 11),
                    ),
                    Text(
                      '+${AppFormatters.number(session.surplusValue)}',
                      style: TextStyle(
                        color: p.success,
                        fontWeight: FontWeight.w900,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? accent.withAlpha(p.isDark ? 38 : 24) : p.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : p.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? accent : p.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _StocktakeItemCard extends StatelessWidget {
  final StocktakeItemEntity item;
  final bool editable;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onEditTap;
  final VoidCallback onDelete;

  const _StocktakeItemCard({
    required this.item,
    required this.editable,
    required this.onDecrement,
    required this.onIncrement,
    required this.onEditTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final varColor = item.isShortage
        ? p.danger
        : (item.isSurplus ? p.success : p.textSecondary);
    final statusLabel = item.isShortage
        ? 'st_tag_shortage'.tr
        : (item.isSurplus ? 'st_tag_surplus'.tr : 'st_tag_matched'.tr);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isMatched ? p.border : varColor.withAlpha(115),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.materialName,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${'code_label'.tr}: ${item.materialCode}${item.barCode.isNotEmpty ? ' • ${item.barCode}' : ''} • ${item.unit}',
                      style: TextStyle(color: p.textSecondary, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: varColor.withAlpha(24),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.isMatched
                      ? statusLabel
                      : '$statusLabel ${item.varianceQty > 0 ? '+' : ''}${AppFormatters.number(item.varianceQty)}',
                  style: TextStyle(
                    color: varColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                ),
              ),
              if (editable)
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.only(right: 6, left: 2),
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: p.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: p.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'st_system_qty'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 10.5),
                      ),
                      Text(
                        AppFormatters.number(item.systemQty),
                        style: TextStyle(
                          color: p.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'st_variance_val'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 10.5),
                      ),
                      Text(
                        '${item.varianceValue > 0 ? '+' : ''}${AppFormatters.number(item.varianceValue)}',
                        style: TextStyle(
                          color: varColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (editable)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _StepperBtn(icon: Icons.remove_rounded, onTap: onDecrement),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: onEditTap,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 52),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: p.primary.withAlpha(24),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.primary.withAlpha(110)),
                          ),
                          child: Text(
                            AppFormatters.number(item.actualQty),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.primary,
                              fontWeight: FontWeight.w900,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _StepperBtn(icon: Icons.add_rounded, onTap: onIncrement),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'st_actual_qty'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 10.5),
                      ),
                      Text(
                        AppFormatters.number(item.actualQty),
                        style: TextStyle(
                          color: p.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 14.5,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (item.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '📝 ${item.notes}',
              style: TextStyle(color: p.textSecondary, fontSize: 11.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: p.border),
        ),
        child: Icon(icon, size: 18, color: p.textPrimary),
      ),
    );
  }
}
