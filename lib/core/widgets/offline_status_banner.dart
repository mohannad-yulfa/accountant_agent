import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../local_db/local_database_service.dart';
import '../theme/app_palette.dart';
import '../utils/formatters.dart';

class OfflineStatusBanner extends StatelessWidget {
  final VoidCallback onRetry;

  const OfflineStatusBanner({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final localDb = Get.find<LocalDatabaseService>();

    return Obx(() {
      if (!localDb.isOffline.value) return const SizedBox.shrink();

      final lastSync = localDb.lastSyncedAt.value;
      final lastSyncText = lastSync != null
          ? AppFormatters.dateTime(lastSync.toIso8601String())
          : '-';

      return SafeArea(
        bottom: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: p.warning.withAlpha(p.isDark ? 32 : 24),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.warning.withAlpha(115)),
          ),
          child: Row(
            children: [
              Icon(Icons.cloud_off_rounded, color: p.warning, size: 19),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'offline_mode_title'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'offline_last_sync'.trParams({'time': lastSyncText}),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: p.warning,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'retry'.tr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
