import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../features/export/presentation/controllers/export_controller.dart';
import '../../theme/app_palette.dart';

class ChartPngButton extends StatelessWidget {
  final GlobalKey captureKey;
  final String baseFileName;

  const ChartPngButton({
    super.key,
    required this.captureKey,
    required this.baseFileName,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final exportCtrl = Get.find<ExportController>();

    return Obx(() {
      // Hide button cleanly during snapshot capture so exported PNG has no UI chrome
      if (exportCtrl.isExporting.value) {
        return const SizedBox(width: 32, height: 32);
      }

      return Tooltip(
        message: 'tooltip_export_png'.tr,
        child: InkWell(
          onTap: () => exportCtrl.exportWidgetAsPng(
            captureKey: captureKey,
            baseFileName: baseFileName,
          ),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: p.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.border),
            ),
            child: Icon(
              Icons.image_outlined,
              size: 16,
              color: p.primary,
            ),
          ),
        ),
      );
    });
  }
}
