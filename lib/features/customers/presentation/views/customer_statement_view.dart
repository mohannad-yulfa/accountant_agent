import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/export_action_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/customer_entities.dart';
import '../controllers/customers_controller.dart';

class CustomerStatementView extends StatefulWidget {
  const CustomerStatementView({super.key});

  @override
  State<CustomerStatementView> createState() => _CustomerStatementViewState();
}

class _CustomerStatementViewState extends State<CustomerStatementView> {
  final GlobalKey _captureKey = GlobalKey();
  CustomerEntity? _customer;
  Future<List<CustomerStatementLineEntity>>? _statementFuture;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is CustomerEntity) {
      _customer = arg;
      _statementFuture = Get.find<CustomersController>().fetchStatement(arg.guid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final customer = _customer;
    if (customer == null) {
      return Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(title: Text('statement_title'.tr)),
        body: AppEmptyState(
          icon: Icons.person_off_outlined,
          message: 'statement_no_arg'.tr,
        ),
      );
    }

    final balanceLabel = customer.currentBalance > 0
        ? 'debit_desc'.tr
        : (customer.currentBalance < 0 ? 'credit_desc'.tr : 'balanced'.tr);

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        elevation: 0,
        title: Text(
          '${'statement_title'.tr}: ${customer.customerName}',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: ExportActionButton(
                endpoint: ApiEndpoints.exportCustomerStatement(customer.guid),
                baseFileName: 'statement_${customer.number}',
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
                // Balance Hero Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: p.heroGradient,
                    ),
                    border: Border.all(color: p.primary.withAlpha(75)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              customer.customerName,
                              style: TextStyle(
                                color: p.heroText,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${'current_balance'.tr} ($balanceLabel)',
                              style: TextStyle(
                                color: p.heroSubtext,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppFormatters.number(customer.currentBalance.abs()),
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: p.heroText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: p.heroPanelBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.heroPanelBorder),
                        ),
                        child: Text(
                          '${'number_label'.tr} #${customer.number}',
                          style: TextStyle(
                            color: p.heroText,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Statement Lines
                FutureBuilder<List<CustomerStatementLineEntity>>(
                  future: _statementFuture,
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
                    final lines = snapshot.data ?? [];
                    if (lines.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: AppEmptyState(
                          icon: Icons.receipt_outlined,
                          message: 'statement_empty'.tr,
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: lines.length,
                      itemBuilder: (_, index) {
                        final line = lines[index];
                        final isDebit = line.debit > 0;
                        final amount = isDebit ? line.debit : line.credit;
                        final color = isDebit ? p.danger : p.success;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(color: p.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: color.withAlpha(26),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  isDebit
                                      ? Icons.arrow_upward_rounded
                                      : Icons.arrow_downward_rounded,
                                  color: color,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${line.entryType} #${line.entryNumber}',
                                            style: TextStyle(
                                              color: p.textPrimary,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 14.5,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${isDebit ? 'debit'.tr : 'credit'.tr}: ${AppFormatters.number(amount)}',
                                          style: TextStyle(
                                            color: color,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Text(
                                          AppFormatters.dateOnly(line.entryDate),
                                          style: TextStyle(
                                            color: p.textSecondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: (line.isPosted == 1
                                                    ? p.success
                                                    : p.warning)
                                                .withAlpha(26),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            line.isPosted == 1
                                                ? 'posted'.tr
                                                : 'unposted'.tr,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: line.isPosted == 1
                                                  ? p.success
                                                  : p.warning,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (line.notes.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        line.notes,
                                        style: TextStyle(
                                          color: p.textPrimary.withAlpha(210),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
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
