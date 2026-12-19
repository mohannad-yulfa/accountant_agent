import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/config/app_role_service.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/export_action_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/invoice_entities.dart';
import '../controllers/invoices_controller.dart';

class InvoiceDetailsView extends StatefulWidget {
  const InvoiceDetailsView({super.key});

  @override
  State<InvoiceDetailsView> createState() => _InvoiceDetailsViewState();
}

class _InvoiceDetailsViewState extends State<InvoiceDetailsView> {
  final GlobalKey _captureKey = GlobalKey();
  InvoiceSummaryEntity? _invoice;
  Future<List<InvoiceItemEntity>>? _itemsFuture;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is InvoiceSummaryEntity) {
      _invoice = arg;
      _itemsFuture = Get.find<InvoicesController>().fetchInvoiceItems(arg.guid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final invoice = _invoice;
    if (invoice == null) {
      return Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(title: Text('invoice_details_title'.tr)),
        body: AppEmptyState(
          icon: Icons.receipt_long_outlined,
          message: 'invoice_no_arg'.tr,
        ),
      );
    }

    final paymentLabel = invoice.isCreditPayment ? 'credit_pay'.tr : 'cash'.tr;

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        elevation: 0,
        title: Text(
          '${invoice.invoiceType} #${invoice.invoiceNumber}',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: ExportActionButton(
                endpoint: ApiEndpoints.exportInvoiceDetails(invoice.guid),
                baseFileName: 'invoice_${invoice.invoiceNumber}',
                captureKey: _captureKey,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: RepaintBoundary(
          key: _captureKey,
          child: Container(
            color: p.background,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Invoice Hero Summary
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: p.heroGradient,
                    ),
                    border: Border.all(color: p.primary.withAlpha(75)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${invoice.invoiceType} #${invoice.invoiceNumber}',
                                  style: TextStyle(
                                    color: p.heroSubtext,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  invoice.customerName,
                                  style: TextStyle(
                                    color: p.heroText,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(32),
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: Colors.white.withAlpha(75)),
                            ),
                            child: Text(
                              paymentLabel,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                color: p.heroText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${'date_label'.tr}: ${AppFormatters.dateOnly(invoice.invoiceDate)}  •  ${'status_label'.tr}: ${invoice.isPosted == 1 ? 'posted_fem'.tr : 'unposted_fem'.tr}',
                        style: TextStyle(color: p.heroSubtext, fontSize: 12.5),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          color: p.heroPanelBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.heroPanelBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _SummaryMetric(
                              label: 'net_total'.tr,
                              value: AppFormatters.currency(invoice.netTotal,
                                  symbol: invoice.currencyCode),
                              labelColor: p.heroSubtext,
                              valueColor: p.heroText,
                            ),
                            _SummaryMetric(
                              label: 'discount_label'.tr,
                              value: AppFormatters.currency(
                                  invoice.totalDiscount,
                                  symbol: invoice.currencyCode),
                              labelColor: p.heroSubtext,
                              valueColor: p.heroSubtext,
                            ),
                            if (Get.find<AppRoleService>().canViewProfits)
                            _SummaryMetric(
                              label: 'profit_label'.tr,
                              value: AppFormatters.currency(invoice.profits,
                                  symbol: invoice.currencyCode),
                              labelColor: p.heroSubtext,
                              valueColor:
                                  invoice.profits >= 0 ? p.success : p.danger,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Invoice Line Items
                FutureBuilder<List<InvoiceItemEntity>>(
                  future: _itemsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Padding(
                        padding: const EdgeInsets.all(36),
                        child: Center(
                          child: CircularProgressIndicator(color: p.primary),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: p.danger),
                          ),
                        ),
                      );
                    }
                    final items = snapshot.data ?? [];
                    if (items.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: AppEmptyState(
                          icon: Icons.inventory_outlined,
                          message: 'invoice_items_empty'.tr,
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      itemBuilder: (_, index) {
                        final item = items[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(color: p.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.materialName,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.currency(item.lineTotal,
                                        symbol: invoice.currencyCode),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: p.primary,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${'qty_label'.tr}: ${AppFormatters.number(item.qty)} (${item.unit})  ×  ${'price_label'.tr}: ${AppFormatters.number(item.unitPrice)}',
                                style: TextStyle(
                                  color: p.textPrimary.withAlpha(215),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${'code_label'.tr}: ${item.materialCode}  •  ${'store_label'.tr}: ${item.storeName.isEmpty ? "-" : item.storeName}',
                                style: TextStyle(
                                    fontSize: 12, color: p.textSecondary),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;

  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11.5, color: labelColor)),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
              fontWeight: FontWeight.w800, fontSize: 15, color: valueColor),
        ),
      ],
    );
  }
}
