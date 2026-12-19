import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_palette.dart';
import '../../utils/formatters.dart';
import 'chart_png_button.dart';

class BarChartItem {
  final String label;
  final double value;
  final Color color;
  final String? valueText;

  const BarChartItem({
    required this.label,
    required this.value,
    required this.color,
    this.valueText,
  });
}

class HorizontalBarChartCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<BarChartItem> items;
  final String? exportFileName;

  const HorizontalBarChartCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.items,
    this.exportFileName,
  });

  @override
  State<HorizontalBarChartCard> createState() => _HorizontalBarChartCardState();
}

class _HorizontalBarChartCardState extends State<HorizontalBarChartCard> {
  final GlobalKey _captureKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final maxVal = widget.items.isEmpty
        ? 0.0
        : widget.items.map((e) => e.value.abs()).reduce(math.max);

    return RepaintBoundary(
      key: _captureKey,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.border),
          boxShadow: [
            if (!p.isDark)
              BoxShadow(
                color: p.shadowColor,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: TextStyle(color: p.textSecondary, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                if (widget.exportFileName != null && widget.items.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  ChartPngButton(
                    captureKey: _captureKey,
                    baseFileName: widget.exportFileName!,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            if (widget.items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'chart_empty'.tr,
                    style: TextStyle(color: p.textSecondary, fontSize: 12.5),
                  ),
                ),
              )
            else
              ...widget.items.map((item) {
                final ratio = maxVal > 0
                    ? (item.value.abs() / maxVal).clamp(0.06, 1.0)
                    : 0.06;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.valueText ?? AppFormatters.compact(item.value),
                            style: TextStyle(
                              color: item.color,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Stack(
                          children: [
                            Container(
                              height: 8,
                              width: double.infinity,
                              color: p.background,
                            ),
                            FractionallySizedBox(
                              widthFactor: ratio,
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  color: item.color,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
