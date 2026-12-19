import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/config/export_storage_config_service.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/file_saver_service.dart';
import '../../../../core/utils/widget_capture_service.dart';
import '../../domain/entities/export_format.dart';
import '../../domain/usecases/export_report_usecase.dart';
import '../widgets/export_dialogs.dart';

class ExportController extends GetxController {
  final ExportReportUseCase _exportReportUseCase;
  final FileSaverService _fileSaver;
  final WidgetCaptureService _widgetCapture;
  final ExportStorageConfigService _storageConfig;

  ExportController(
    this._exportReportUseCase,
    this._fileSaver,
    this._widgetCapture,
    this._storageConfig,
  );

  final RxBool isExporting = false.obs;

  Future<void> exportReport({
    required String endpoint,
    required String baseFileName,
    required ExportFormat format,
    Map<String, dynamic>? queryParameters,
    GlobalKey? captureKey,
  }) async {
    if (format == ExportFormat.png) {
      if (captureKey == null) {
        AppSnackbar.show(
          title: 'export_fail_title'.tr,
          message: 'err_capture_png'.tr,
          isError: true,
        );
        return;
      }
      return exportWidgetAsPng(
        captureKey: captureKey,
        baseFileName: baseFileName,
      );
    }

    if (isExporting.value) return;

    final mode = await _resolveSaveMode(format);
    if (mode == null) return;

    isExporting.value = true;
    try {
      final bytes = await _exportReportUseCase(
        endpoint: endpoint,
        format: format,
        queryParameters: queryParameters,
      );

      await _persistAndPromptActions(
        bytes: bytes,
        baseFileName: baseFileName,
        format: format,
        mode: mode,
      );
    } catch (e) {
      AppSnackbar.show(
        title: 'export_fail_title'.tr,
        message: e.toString(),
        isError: true,
      );
    } finally {
      isExporting.value = false;
    }
  }

  Future<void> exportWidgetAsPng({
    required GlobalKey captureKey,
    required String baseFileName,
    double pixelRatio = 2.0,
  }) async {
    if (isExporting.value) return;

    final mode = await _resolveSaveMode(ExportFormat.png);
    if (mode == null) return;

    isExporting.value = true;
    try {
      final bytes = await _widgetCapture.capturePng(
        captureKey,
        pixelRatio: pixelRatio,
      );

      await _persistAndPromptActions(
        bytes: bytes,
        baseFileName: baseFileName,
        format: ExportFormat.png,
        mode: mode,
      );
    } catch (e) {
      AppSnackbar.show(
        title: 'export_fail_title'.tr,
        message: e.toString(),
        isError: true,
      );
    } finally {
      isExporting.value = false;
    }
  }

  Future<ChosenExportSaveMode?> _resolveSaveMode(ExportFormat format) async {
    switch (_storageConfig.exportBehavior.value) {
      case DefaultExportBehavior.alwaysAuto:
        return ChosenExportSaveMode.autoDefault;
      case DefaultExportBehavior.alwaysFree:
        return ChosenExportSaveMode.freeLocation;
      case DefaultExportBehavior.askEveryTime:
        return await Get.bottomSheet<ChosenExportSaveMode>(
          ExportSaveModeSheet(
            format: format,
            storageConfig: _storageConfig,
          ),
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
        );
    }
  }

  Future<void> _persistAndPromptActions({
    required Uint8List bytes,
    required String baseFileName,
    required ExportFormat format,
    required ChosenExportSaveMode mode,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${baseFileName}_$timestamp.${format.queryValue}';

    SavedExportOutcome? outcome;
    if (mode == ChosenExportSaveMode.autoDefault) {
      outcome = await _fileSaver.saveToDefaultCompanyTree(
        bytes: bytes,
        fileName: fileName,
        format: format,
      );
    } else {
      outcome = await _fileSaver.saveFreeLocation(
        bytes: bytes,
        fileName: fileName,
        format: format,
      );
    }

    if (outcome == null) return;

    final savedOutcome = outcome;
    await Get.dialog(
      ExportCompletedDialog(
        outcome: savedOutcome,
        onView: () => _fileSaver.openFile(savedOutcome),
        onShare: () => _fileSaver.shareFile(savedOutcome),
      ),
      barrierDismissible: true,
    );
  }
}
