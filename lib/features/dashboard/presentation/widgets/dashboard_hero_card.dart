import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/dashboard_entities.dart';

class DashboardHeroCard extends StatelessWidget {
  final DashboardSummaryEntity data;
  final VoidCallback onOpenCustomers;

  const DashboardHeroCard({
    super.key,
    required this.data,
    required this.onOpenCustomers,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hasReceivables = data.totalCustomersReceivables > 0;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: p.heroGradient,
        ),
        border: Border.all(color: p.primary.withAlpha(p.isDark ? 90 : 40)),
        boxShadow: [
          BoxShadow(
            color: p.primary.withAlpha(p.isDark ? 45 : 60),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'today_sales'.tr,
                style: TextStyle(
                  color: p.heroSubtext,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withAlpha(65)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.visibility_outlined, size: 14, color: p.heroText),
                    const SizedBox(width: 5),
                    Text(
                      'read_only'.tr,
                      style: TextStyle(
                        color: p.heroText,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            AppFormatters.number(data.todaySalesTotal),
            style: TextStyle(
              color: p.heroText,
              fontSize: 36,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: p.heroPanelBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.heroPanelBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(28),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 18,
                          color: hasReceivables ? p.warning : p.heroText,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'total_receivables'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.heroSubtext.withAlpha(220),
                                fontSize: 11.5,
                              ),
                            ),
                            Text(
                              AppFormatters.number(data.totalCustomersReceivables),
                              style: TextStyle(
                                color: p.heroText,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onOpenCustomers,
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(36),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      'details'.tr,
                      style: TextStyle(
                        color: p.heroText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
