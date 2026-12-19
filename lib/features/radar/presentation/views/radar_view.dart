import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/export_action_button.dart';
import '../../../../core/widgets/header_icon_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/radar_entities.dart';
import '../controllers/radar_controller.dart';

class RadarView extends GetView<RadarController> {
  const RadarView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'radar_title'.tr,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'radar_subtitle'.tr,
                          style:
                              TextStyle(fontSize: 12, color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  ExportActionButton(
                    endpoint: ApiEndpoints.exportRadar,
                    baseFileName: 'financial_radar',
                    queryParametersBuilder: () => controller.exportQueryParams,
                    captureKey: controller.reportCaptureKey,
                  ),
                  const SizedBox(width: 8),
                  HeaderIconButton(
                    icon: Icons.tune_rounded,
                    tooltip: 'radar_settings_tooltip'.tr,
                    onTap: () => Get.toNamed(AppRoutes.settings),
                  ),
                  const SizedBox(width: 8),
                  HeaderIconButton(
                    icon: Icons.refresh_rounded,
                    tooltip: 'tooltip_refresh'.tr,
                    onTap: controller.fetchRadar,
                  ),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.report.value == null) {
                  return Center(
                    child: CircularProgressIndicator(color: p.primary),
                  );
                }

                if (controller.errorMessage.value.isNotEmpty &&
                    controller.report.value == null) {
                  return AppErrorCard(
                    message: controller.errorMessage.value,
                    onRetry: controller.fetchRadar,
                    onSecondaryAction: () => Get.toNamed(AppRoutes.settings),
                    secondaryLabel: 'configure_ip'.tr,
                  );
                }

                final data = controller.report.value;
                if (data == null) return const SizedBox.shrink();

                final filter = controller.selectedFilter.value;
                final showLoss = filter == 0 || filter == 1;
                final showDiscount = filter == 0 || filter == 2;
                final showUnposted = filter == 0 || filter == 3;
                final showStagnant = filter == 0 || filter == 4;

                final hasVisibleItems =
                    (showLoss && data.lossInvoices.isNotEmpty) ||
                        (showDiscount &&
                            data.highDiscountInvoices.isNotEmpty) ||
                        (showUnposted && data.unpostedInvoices.isNotEmpty) ||
                        (showStagnant && data.stagnantCustomers.isNotEmpty);

                return RefreshIndicator(
                  color: p.primary,
                  backgroundColor: p.surface,
                  onRefresh: controller.fetchRadar,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
                    children: [
                      RepaintBoundary(
                        key: controller.reportCaptureKey,
                        child: Container(
                          color: p.background,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _RadarHeroCard(report: data),
                              const SizedBox(height: 14),

                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _FilterChipPill(
                                      label:
                                          '${'radar_filter_all'.tr} (${data.summary.totalAlerts})',
                                      selected: filter == 0,
                                      accent: p.primary,
                                      onTap: () => controller.setFilter(0),
                                    ),
                                    const SizedBox(width: 8),
                                    _FilterChipPill(
                                      label:
                                          '${'radar_cat_loss'.tr} (${data.summary.lossInvoicesCount})',
                                      selected: filter == 1,
                                      accent: p.danger,
                                      onTap: () => controller.setFilter(1),
                                    ),
                                    const SizedBox(width: 8),
                                    _FilterChipPill(
                                      label:
                                          '${'radar_cat_discount'.tr} (${data.summary.highDiscountInvoicesCount})',
                                      selected: filter == 2,
                                      accent: p.primary,
                                      onTap: () => controller.setFilter(2),
                                    ),
                                    const SizedBox(width: 8),
                                    _FilterChipPill(
                                      label:
                                          '${'radar_cat_unposted'.tr} (${data.summary.unpostedInvoicesCount})',
                                      selected: filter == 3,
                                      accent: p.warning,
                                      onTap: () => controller.setFilter(3),
                                    ),
                                    const SizedBox(width: 8),
                                    _FilterChipPill(
                                      label:
                                          '${'radar_cat_stagnant'.tr} (${data.summary.stagnantDebtCustomersCount})',
                                      selected: filter == 4,
                                      accent: p.info,
                                      onTap: () => controller.setFilter(4),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),

                              if (data.summary.totalAlerts == 0)
                                const _AllClearCard()
                              else if (!hasVisibleItems)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 28),
                                  child: AppEmptyState(
                                    icon: Icons.verified_user_outlined,
                                    message: 'radar_category_empty'.tr,
                                  ),
                                )
                              else ...[
                                if (showLoss &&
                                    data.lossInvoices.isNotEmpty) ...[
                                  _SectionHeader(
                                    icon: Icons.trending_down_rounded,
                                    title: 'radar_section_loss'.tr,
                                    badgeText: '${data.lossInvoices.length}',
                                    accent: p.danger,
                                  ),
                                  const SizedBox(height: 8),
                                  ...data.lossInvoices.map(
                                    (inv) => _RiskyInvoiceCard(
                                      alert: inv,
                                      accent: p.danger,
                                      onTap: () =>
                                          controller.openInvoiceDetails(inv),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                if (showDiscount &&
                                    data.highDiscountInvoices.isNotEmpty) ...[
                                  _SectionHeader(
                                    icon: Icons.percent_rounded,
                                    title: 'radar_section_discount'.tr,
                                    badgeText:
                                        '${data.highDiscountInvoices.length}',
                                    accent: p.primary,
                                  ),
                                  const SizedBox(height: 8),
                                  ...data.highDiscountInvoices.map(
                                    (inv) => _RiskyInvoiceCard(
                                      alert: inv,
                                      accent: p.primary,
                                      onTap: () =>
                                          controller.openInvoiceDetails(inv),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                if (showUnposted &&
                                    data.unpostedInvoices.isNotEmpty) ...[
                                  _SectionHeader(
                                    icon: Icons.pending_actions_rounded,
                                    title: 'radar_section_unposted'.tr,
                                    badgeText:
                                        '${data.unpostedInvoices.length}',
                                    accent: p.warning,
                                  ),
                                  const SizedBox(height: 8),
                                  ...data.unpostedInvoices.map(
                                    (inv) => _RiskyInvoiceCard(
                                      alert: inv,
                                      accent: p.warning,
                                      onTap: () =>
                                          controller.openInvoiceDetails(inv),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                if (showStagnant &&
                                    data.stagnantCustomers.isNotEmpty) ...[
                                  _SectionHeader(
                                    icon: Icons.hourglass_bottom_rounded,
                                    title: 'radar_section_stagnant'.tr,
                                    badgeText:
                                        '${data.stagnantCustomers.length}',
                                    accent: p.info,
                                  ),
                                  const SizedBox(height: 8),
                                  ...data.stagnantCustomers.map(
                                    (cust) => _StagnantDebtCard(
                                      alert: cust,
                                      controller: controller,
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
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

class _RadarHeroCard extends StatelessWidget {
  final RadarReportEntity report;

  const _RadarHeroCard({required this.report});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = report.summary;
    final t = report.thresholds;
    final isSafe = s.totalAlerts == 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isSafe
              ? const [Color(0xFF065F46), Color(0xFF10B981)]
              : p.heroGradient,
        ),
        border: Border.all(
          color: (isSafe ? p.success : p.primary).withAlpha(90),
        ),
        boxShadow: [
          BoxShadow(
            color: (isSafe ? p.success : p.primary).withAlpha(45),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(32),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isSafe ? Icons.verified_user_rounded : Icons.radar_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSafe
                          ? 'radar_status_safe'.tr
                          : 'radar_status_alerts'.trParams({
                              'count': '${s.totalAlerts}',
                            }),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isSafe
                          ? 'radar_status_safe_sub'.tr
                          : 'radar_critical_summary'.trParams({
                              'critical': '${s.criticalAlerts}',
                              'stagnant': AppFormatters.compact(
                                s.totalStagnantDebtAmount,
                              ),
                            }),
                      style: TextStyle(
                        color: Colors.white.withAlpha(220),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
                _HeroMiniStat(
                  label: 'radar_cat_loss'.tr,
                  value: '${s.lossInvoicesCount}',
                ),
                _HeroMiniStat(
                  label: 'radar_cat_discount'.tr,
                  value: '${s.highDiscountInvoicesCount}',
                ),
                _HeroMiniStat(
                  label: 'radar_cat_unposted'.tr,
                  value: '${s.unpostedInvoicesCount}',
                ),
                _HeroMiniStat(
                  label: 'radar_cat_stagnant'.tr,
                  value: '${s.stagnantDebtCustomersCount}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _ThresholdTag(
                text:
                    '${'radar_rule_discount'.tr}: ≥ ${t.highDiscountPercent.toStringAsFixed(0)}%',
              ),
              _ThresholdTag(
                text: '${'radar_rule_unposted'.tr}: ≥ ${t.unpostedHours}h',
              ),
              _ThresholdTag(
                text: '${'radar_rule_stagnant'.tr}: ≥ ${t.stagnantDebtDays}d',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _HeroMiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withAlpha(205),
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ThresholdTag extends StatelessWidget {
  final String text;

  const _ThresholdTag({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(28),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withAlpha(55)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _FilterChipPill({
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
      borderRadius: BorderRadius.circular(13),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? accent.withAlpha(p.isDark ? 40 : 26) : p.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? accent : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? accent : p.textSecondary,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String badgeText;
  final Color accent;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.badgeText,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: accent.withAlpha(28),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: accent),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: accent.withAlpha(28),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            badgeText,
            style: TextStyle(
              color: accent,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _RiskyInvoiceCard extends StatelessWidget {
  final RiskyInvoiceAlertEntity alert;
  final Color accent;
  final VoidCallback onTap;

  const _RiskyInvoiceCard({
    required this.alert,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final sevColor = alert.isCritical ? p.danger : accent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: sevColor.withAlpha(110)),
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
                      '${alert.invoiceType} #${alert.invoiceNumber}',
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
                      color: sevColor.withAlpha(28),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      alert.isCritical
                          ? 'radar_sev_critical'.tr
                          : 'radar_sev_warning'.tr,
                      style: TextStyle(
                        color: sevColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                '${alert.customerName}  •  ${AppFormatters.dateOnly(alert.invoiceDate)}',
                style: TextStyle(color: p.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: sevColor.withAlpha(18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        size: 16, color: sevColor),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        alert.reason,
                        style: TextStyle(
                          color: sevColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${'net_total'.tr}: ${AppFormatters.currency(alert.netTotal, symbol: alert.currencyCode)}',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                  if (alert.totalDiscount > 0)
                    Text(
                      '${'discount_label'.tr}: ${alert.discountPercent.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: p.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  if (alert.profits != 0)
                    Text(
                      '${'profit_label'.tr}: ${AppFormatters.number(alert.profits)}',
                      style: TextStyle(
                        color: alert.profits < 0 ? p.danger : p.success,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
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
}

class _StagnantDebtCard extends StatelessWidget {
  final StagnantDebtAlertEntity alert;
  final RadarController controller;

  const _StagnantDebtCard({
    required this.alert,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = alert.isCritical ? p.danger : p.warning;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withAlpha(110)),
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
            InkWell(
              onTap: () => controller.openCustomerStatement(alert),
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withAlpha(26),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: accent.withAlpha(85)),
                    ),
                    child: Text(
                      alert.customerName.isNotEmpty
                          ? alert.customerName[0]
                          : '#',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.customerName,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${'number_label'.tr} #${alert.customerNumber}  •  ${alert.phone.isNotEmpty ? alert.phone : 'no_phone'.tr}',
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
                        AppFormatters.number(alert.currentBalance),
                        style: TextStyle(
                          color: p.danger,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withAlpha(24),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          'radar_days_overdue'.trParams({
                            'days': '${alert.daysSinceLastPayment}',
                          }),
                          style: TextStyle(
                            color: accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: p.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.border),
              ),
              child: Text(
                alert.reason,
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),

            Obx(() {
              final isSendingPdf =
                  controller.sharingCustomerGuid.value == alert.customerGuid;

              return Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () => controller.shareTextReminder(alert),
                      icon: const Icon(Icons.chat_rounded, size: 17),
                      label: Text(
                        'radar_btn_whatsapp'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    flex: 3,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.primary,
                        side: BorderSide(color: p.primary.withAlpha(140)),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isSendingPdf
                          ? null
                          : () =>
                              controller.shareReminderWithStatementPdf(alert),
                      icon: isSendingPdf
                          ? SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: p.primary,
                              ),
                            )
                          : const Icon(Icons.picture_as_pdf_rounded, size: 16),
                      label: Text(
                        'radar_btn_with_pdf'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Tooltip(
                    message: 'radar_btn_copy'.tr,
                    child: InkWell(
                      onTap: () => controller.copyReminderMessage(alert),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: p.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.border),
                        ),
                        child: Icon(
                          Icons.copy_rounded,
                          size: 17,
                          color: p.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _AllClearCard extends StatelessWidget {
  const _AllClearCard();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.success.withAlpha(90)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.success.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.verified_rounded, size: 42, color: p.success),
          ),
          const SizedBox(height: 14),
          Text(
            'radar_all_clear_title'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'radar_all_clear_body'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
