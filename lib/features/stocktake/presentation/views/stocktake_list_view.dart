import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/config/app_role_service.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/header_icon_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/stocktake_entities.dart';
import '../controllers/stocktake_controller.dart';

class StocktakeListView extends GetView<StocktakeController> {
  final bool embeddedInShell;

  const StocktakeListView({super.key, this.embeddedInShell = false});

  void _showNewSessionDialog(BuildContext context) {
    final p = context.palette;
    final titleCtrl = TextEditingController(
      text:
          '${'st_default_session_title'.tr} ${AppFormatters.dateOnly(DateTime.now().toIso8601String())}',
    );
    final whCtrl = TextEditingController(text: 'st_default_warehouse'.tr);
    final userCtrl = TextEditingController(text: Get.find<AppRoleService>().effectiveEmployeeName);
    final notesCtrl = TextEditingController();
    final preloadAll = false.obs;

    Get.dialog(
      Dialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: p.border),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: p.primary.withAlpha(28),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.qr_code_scanner_rounded,
                      color: p.primary,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'st_new_session_title'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'st_field_title'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: titleCtrl,
                style: TextStyle(color: p.textPrimary, fontSize: 14),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'st_field_warehouse'.tr,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: whCtrl,
                          style: TextStyle(color: p.textPrimary, fontSize: 13.5),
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
                          'st_field_user'.tr,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: userCtrl,
                          style: TextStyle(color: p.textPrimary, fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'st_field_notes'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                style: TextStyle(color: p.textPrimary, fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'st_field_notes_hint'.tr,
                ),
              ),
              const SizedBox(height: 14),
              Obx(
                () => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: p.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.border),
                  ),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: p.primary,
                    value: preloadAll.value,
                    onChanged: (v) => preloadAll.value = v,
                    title: Text(
                      'st_preload_all_title'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'st_preload_all_sub'.tr,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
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
                        Get.back();
                        controller.createNewSession(
                          title: titleCtrl.text,
                          warehouseName: whCtrl.text,
                          createdBy: userCtrl.text,
                          notes: notesCtrl.text,
                          preloadAllMaterials: preloadAll.value,
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 19),
                      label: Text(
                        'st_start_btn'.tr,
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

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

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
              'st_title'.tr,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            Text(
              'st_subtitle'.tr,
              style: TextStyle(fontSize: 11.5, color: p.textSecondary),
            ),
          ],
        ),
        automaticallyImplyLeading: !embeddedInShell,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Center(
              child: HeaderIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'tooltip_refresh'.tr,
                onTap: controller.loadSessions,
              ),
            ),
          ),
          if (embeddedInShell)
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 4),
              child: Center(
                child: HeaderIconButton(
                  icon: Icons.tune_rounded,
                  tooltip: 'tooltip_settings'.tr,
                  onTap: () => Get.toNamed(AppRoutes.settings),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: embeddedInShell ? 'fab_stocktake_shell' : 'fab_stocktake_page',
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        onPressed: () => _showNewSessionDialog(context),
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: Text(
          'st_new_session_fab'.tr,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Obx(() {
        return RefreshIndicator(
          color: p.primary,
          backgroundColor: p.surface,
          onRefresh: controller.loadSessions,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
            children: [
              // 1. Safe Inbox Web URL Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.success.withAlpha(90)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: p.success.withAlpha(26),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.verified_user_rounded,
                        color: p.success,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'st_inbox_banner_title'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            controller.inboxWebUrl,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              color: p.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'st_copy_inbox_url'.tr,
                      onPressed: controller.copyInboxUrl,
                      icon: Icon(Icons.copy_rounded, size: 18, color: p.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 2. KPI Strip
              Row(
                children: [
                  Expanded(
                    child: _MiniKpi(
                      label: 'st_kpi_drafts'.tr,
                      value: '${controller.activeDraftsCount}',
                      color: p.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniKpi(
                      label: 'st_kpi_waiting'.tr,
                      value: '${controller.waitingAccountantCount}',
                      color: p.warning,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniKpi(
                      label: 'st_kpi_approved'.tr,
                      value: '${controller.approvedCount}',
                      color: p.success,
                    ),
                  ),
                ],
              ),

              // 3. Pending Offline Upload Banner
              if (controller.pendingSyncCount > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: p.warning.withAlpha(24),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.warning.withAlpha(115)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.cloud_upload_rounded, color: p.warning),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'st_pending_upload_banner'.trParams({
                            'count': '${controller.pendingSyncCount}',
                          }),
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.warning,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        onPressed: controller.isSyncingPending.value
                            ? null
                            : controller.syncPendingNow,
                        child: controller.isSyncingPending.value
                            ? const SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                            : Text(
                                'st_upload_now_btn'.tr,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // 4. Sessions List
              if (controller.isLoading.value && controller.sessions.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: CircularProgressIndicator(color: p.primary),
                  ),
                )
              else if (controller.sessions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: AppEmptyState(
                    icon: Icons.inventory_rounded,
                    message: 'st_empty_sessions'.tr,
                  ),
                )
              else
                ...controller.sessions.map(
                  (s) => _SessionCard(
                    session: s,
                    onTap: () => controller.openSession(s),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _MiniKpi extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniKpi({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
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
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final StocktakeSessionEntity session;
  final VoidCallback onTap;

  const _SessionCard({required this.session, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final badgeInfo = _resolveBadge(p);
    final netVal = session.netVarianceValue;
    final netColor =
        netVal < 0 ? p.danger : (netVal > 0 ? p.success : p.textSecondary);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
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
                      session.title,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeInfo.$2.withAlpha(26),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeInfo.$1,
                      style: TextStyle(
                        color: badgeInfo.$2,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                '${session.warehouseName}  •  ${session.createdBy}  •  ${AppFormatters.dateTime(session.updatedAtUtc)}',
                style: TextStyle(color: p.textSecondary, fontSize: 11.5),
              ),
              if (session.accountantNotes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: p.info.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${'st_accountant_note_prefix'.tr}: ${session.accountantNotes}',
                    style: TextStyle(
                      color: p.info,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: p.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${'st_counted_label'.tr}: ${session.totalItems}',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${'st_discrepancies_label'.tr}: ${session.discrepancyItems}',
                      style: TextStyle(
                        color: session.discrepancyItems > 0
                            ? p.warning
                            : p.success,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${netVal > 0 ? '+' : ''}${AppFormatters.number(netVal)}',
                      style: TextStyle(
                        color: netColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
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
  }

  (String, Color) _resolveBadge(AppPalette p) {
    if (session.isPendingSync) return ('st_status_pending_sync'.tr, p.warning);
    switch (session.status) {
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
}
