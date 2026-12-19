import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/config/export_storage_config_service.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/file_saver_service.dart';
import '../../domain/entities/export_format.dart';

enum ChosenExportSaveMode { autoDefault, freeLocation }

class ExportSaveModeSheet extends StatelessWidget {
  final ExportFormat format;
  final ExportStorageConfigService storageConfig;

  const ExportSaveModeSheet({
    super.key,
    required this.format,
    required this.storageConfig,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final subFolder = storageConfig.subfolderForFormat(format);

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: p.border, width: 1.2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.primary.withAlpha(28),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.folder_special_rounded,
                      color: p.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'choose_save_mode_title'.trParams({
                            'format': format.label,
                          }),
                          style: TextStyle(
                            color: p.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'choose_save_mode_subtitle'.tr,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: Icon(Icons.close_rounded, color: p.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Option 1: Automatic Organized Company Folder
              Obx(() {
                final targetPath =
                    '${storageConfig.resolvedPreviewPath.value}/$subFolder';
                return _ModeTile(
                  icon: Icons.create_new_folder_rounded,
                  accent: p.primary,
                  title: 'save_mode_auto_title'.tr,
                  subtitle: targetPath,
                  isLtrSubtitle: true,
                  onTap: () {
                    try {
                      Get.back(result: ChosenExportSaveMode.autoDefault);
                    } on Exception catch (e) {
                      print(e);
                    }
                  },
                );
              }),
              const SizedBox(height: 10),

              // Option 2: Free Save Anywhere
              _ModeTile(
                icon: Icons.drive_file_move_outlined,
                accent: p.info,
                title: 'save_mode_free_title'.tr,
                subtitle: 'save_mode_free_subtitle'.tr,
                onTap: () =>
                    Get.back(result: ChosenExportSaveMode.freeLocation),
              ),
              const SizedBox(height: 12),

              // Quick link to change default folder / company name
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () {
                    Get.back();
                    Get.toNamed(AppRoutes.settings);
                  },
                  icon: Icon(Icons.tune_rounded, size: 17, color: p.primary),
                  label: Text(
                    'change_default_storage_btn'.tr,
                    style: TextStyle(
                      color: p.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final bool isLtrSubtitle;
  final VoidCallback onTap;

  const _ModeTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    this.isLtrSubtitle = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accent.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textDirection: isLtrSubtitle ? TextDirection.ltr : null,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textSecondary, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: p.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// مربع الحوار الفوري بعد التصدير: يسأل المستخدم بين "عرض" أو "مشاركة"
class ExportCompletedDialog extends StatelessWidget {
  final SavedExportOutcome outcome;
  final VoidCallback onView;
  final VoidCallback onShare;

  const ExportCompletedDialog({
    super.key,
    required this.outcome,
    required this.onView,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Dialog(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: p.border, width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.success.withAlpha(28),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_rounded,
                color: p.success,
                size: 40,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'export_saved_dialog_title'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              outcome.fileName,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: p.primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: p.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border),
              ),
              child: Text(
                outcome.displayPath,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textSecondary, fontSize: 11.5),
              ),
            ),
            if (outcome.usedFallback) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.warning.withAlpha(24),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.warning.withAlpha(115)),
                ),
                child: Column(
                  children: [
                    Text(
                      'export_fallback_warning'.trParams({
                        'intended': outcome.intendedPath ?? '',
                      }),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.warning,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () {
                        Get.find<ExportStorageConfigService>()
                            .openSystemPermissionSettings();
                      },
                      icon: Icon(Icons.security_rounded,
                          size: 16, color: p.primary),
                      label: Text(
                        'storage_open_permissions_btn'.tr,
                        style: TextStyle(
                          color: p.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              'export_saved_dialog_question'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),

            // Two prominent side-by-side buttons: View (عرض) & Share (مشاركة)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: p.primary,
                      foregroundColor: p.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Get.back();
                      onView();
                    },
                    icon: const Icon(Icons.visibility_rounded, size: 19),
                    label: Text(
                      'action_view'.tr,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.primary,
                      side: BorderSide(color: p.primary, width: 1.4),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Get.back();
                      onShare();
                    },
                    icon: const Icon(Icons.share_rounded, size: 19),
                    label: Text(
                      'action_share'.tr,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Get.back(),
              child: Text(
                'action_close'.tr,
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
