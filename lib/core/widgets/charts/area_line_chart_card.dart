import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_palette.dart';
import '../../utils/formatters.dart';
import 'chart_png_button.dart';

class TrendPoint {
  final String label;
  final double value;
  final double secondaryValue;

  const TrendPoint({
    required this.label,
    required this.value,
    this.secondaryValue = 0,
  });
}

class AreaLineChartCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<TrendPoint> points;
  final Color? lineColor;
  final String? exportFileName;

  const AreaLineChartCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.points,
    this.lineColor,
    this.exportFileName,
  });

  @override
  State<AreaLineChartCard> createState() => _AreaLineChartCardState();
}

class _AreaLineChartCardState extends State<AreaLineChartCard> {
  final GlobalKey _captureKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final activeColor = widget.lineColor ?? p.primary;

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
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: activeColor.withAlpha(28),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(Icons.show_chart_rounded,
                      color: activeColor, size: 19),
                ),
                const SizedBox(width: 10),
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
                      Text(
                        widget.subtitle,
                        style: TextStyle(color: p.textSecondary, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                if (widget.exportFileName != null && widget.points.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  ChartPngButton(
                    captureKey: _captureKey,
                    baseFileName: widget.exportFileName!,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (widget.points.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'chart_no_sales'.tr,
                    style: TextStyle(color: p.textSecondary, fontSize: 12.5),
                  ),
                ),
              )
            else ...[
              SizedBox(
                height: 155,
                width: double.infinity,
                child: CustomPaint(
                  painter: _AreaLinePainter(
                    points: widget.points,
                    color: activeColor,
                    gridColor: p.border,
                    dotFillColor: p.surface,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.points.first.label,
                    style: TextStyle(color: p.textSecondary, fontSize: 11),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: activeColor.withAlpha(24),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${'chart_peak'.tr}: ${AppFormatters.compact(widget.points.map((e) => e.value).reduce(math.max))}',
                      style: TextStyle(
                        color: activeColor,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    widget.points.last.label,
                    style: TextStyle(color: p.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AreaLinePainter extends CustomPainter {
  final List<TrendPoint> points;
  final Color color;
  final Color gridColor;
  final Color dotFillColor;

  _AreaLinePainter({
    required this.points,
    required this.color,
    required this.gridColor,
    required this.dotFillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = points.map((e) => e.value).reduce(math.max);
    final safeMax = maxVal <= 0 ? 1.0 : maxVal;

    final gridPaint = Paint()
      ..color = gridColor.withAlpha(140)
      ..strokeWidth = 1;

    for (int i = 0; i <= 3; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final coords = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? size.width / 2
          : (i / (points.length - 1)) * size.width;
      final y =
          size.height - ((points[i].value / safeMax) * (size.height - 22)) - 11;
      coords.add(Offset(x, y));
    }

    if (coords.length > 1) {
      final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (int i = 1; i < coords.length; i++) {
        final prev = coords[i - 1];
        final curr = coords[i];
        final midX = (prev.dx + curr.dx) / 2;
        linePath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
      }

      final areaPath = Path.from(linePath)
        ..lineTo(coords.last.dx, size.height)
        ..lineTo(coords.first.dx, size.height)
        ..close();

      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withAlpha(95), color.withAlpha(8)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(areaPath, areaPaint);
      canvas.drawPath(
        linePath,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round,
      );
    }

    final dotFill = Paint()..color = dotFillColor;
    final dotStroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;

    for (final c in coords) {
      canvas.drawCircle(c, 4.2, dotFill);
      canvas.drawCircle(c, 4.2, dotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _AreaLinePainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.color != color ||
      oldDelegate.gridColor != gridColor;
}
