import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/export/domain/entities/export_format.dart';
import '../../features/export/presentation/controllers/export_controller.dart';
import '../theme/app_palette.dart';

class ExportActionButton extends StatelessWidget {
  final String endpoint;
  final String baseFileName;
  final Map<String, dynamic>? Function()? queryParametersBuilder;
  final GlobalKey? captureKey;

  const ExportActionButton({
    super.key,
    required this.endpoint,
    required this.baseFileName,
    this.queryParametersBuilder,
    this.captureKey,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final exportCtrl = Get.find<ExportController>();

    return Obx(() {
      if (exportCtrl.isExporting.value) {
        return Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: p.border),
          ),
          child: Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: p.primary),
            ),
          ),
        );
      }

      return PopupMenuButton<ExportFormat>(
        color: p.surface,
        tooltip: captureKey != null
            ? 'tooltip_export_all'.tr
            : 'tooltip_export'.tr,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: p.border),
        ),
        onSelected: (format) => exportCtrl.exportReport(
          endpoint: endpoint,
          baseFileName: baseFileName,
          format: format,
          queryParameters: queryParametersBuilder?.call(),
          captureKey: captureKey,
        ),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: ExportFormat.pdf,
            child: Row(
              children: [
                Icon(Icons.picture_as_pdf_rounded, color: p.danger, size: 19),
                const SizedBox(width: 10),
                Text('export_pdf'.tr, style: TextStyle(color: p.textPrimary)),
              ],
            ),
          ),
          PopupMenuItem(
            value: ExportFormat.csv,
            child: Row(
              children: [
                Icon(Icons.table_chart_rounded, color: p.primary, size: 19),
                const SizedBox(width: 10),
                Text('export_csv'.tr, style: TextStyle(color: p.textPrimary)),
              ],
            ),
          ),
          if (captureKey != null)
            PopupMenuItem(
              value: ExportFormat.png,
              child: Row(
                children: [
                  Icon(Icons.image_rounded, color: p.info, size: 19),
                  const SizedBox(width: 10),
                  Text('export_png'.tr, style: TextStyle(color: p.textPrimary)),
                ],
              ),
            ),
        ],
        child: Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: p.border),
            boxShadow: [
              if (!p.isDark)
                BoxShadow(
                  color: p.shadowColor,
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Icon(Icons.ios_share_rounded, size: 19, color: p.primary),
        ),
      );
    });
  }
}
