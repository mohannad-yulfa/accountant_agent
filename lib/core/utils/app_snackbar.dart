import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_palette.dart';

abstract final class AppSnackbar {
  static void show({
    required String title,
    required String message,
    bool isError = false,
    bool isWarning = false,
  }) {
    final ctx = Get.context;
    final palette = ctx != null ? ctx.palette : AppPalette.darkOrange;
    final accent = isError
        ? palette.danger
        : (isWarning ? palette.warning : palette.primary);

    Get.snackbar(
      title,
      message,
      backgroundColor: palette.surface,
      colorText: palette.textPrimary,
      borderColor: accent.withAlpha(140),
      borderWidth: 1.2,
      margin: const EdgeInsets.all(14),
      borderRadius: 16,
      icon: Icon(
        isError
            ? Icons.error_outline_rounded
            : (isWarning
                ? Icons.info_outline_rounded
                : Icons.check_circle_rounded),
        color: accent,
      ),
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
