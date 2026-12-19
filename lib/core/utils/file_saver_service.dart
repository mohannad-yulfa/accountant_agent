import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/export/domain/entities/export_format.dart';
import '../config/export_storage_config_service.dart';

class SavedExportOutcome {
  final String displayPath;
  final String actionFilePath;
  final String fileName;
  final ExportFormat format;
  final bool usedFallback;
  final String? intendedPath;

  const SavedExportOutcome({
    required this.displayPath,
    required this.actionFilePath,
    required this.fileName,
    required this.format,
    this.usedFallback = false,
    this.intendedPath,
  });
}

class FileSaverService {
  final ExportStorageConfigService _storageConfig;

  FileSaverService(this._storageConfig);

  /// 1. الحفظ التلقائي المنظّم:
  /// ينشئ مجلد الشركة وداخله 3 مجلدات (Images / PDF / CSV) في المسار الدائم المختار فعلياً.
  Future<SavedExportOutcome> saveToDefaultCompanyTree({
    required Uint8List bytes,
    required String fileName,
    required ExportFormat format,
  }) async {
    final targetSubfolder = _storageConfig.subfolderForFormat(format);

    if (Platform.isAndroid) {
      await _storageConfig.requestAndroidStoragePermission();
    }

    final basePath = await _storageConfig.resolveBaseDirectory();
    final companyDirPath = _storageConfig.resolveCompanyDirectoryPath(basePath);

    File? writtenFile;
    bool usedFallback = false;

    try {
      writtenFile = await _createTreeAndWrite(
        companyDirPath: companyDirPath,
        targetSubfolder: targetSubfolder,
        fileName: fileName,
        bytes: bytes,
      );
    } on FileSystemException {
      if (Platform.isAndroid) {
        // Retry once after explicitly checking/requesting permission
        final granted = await _storageConfig.requestAndroidStoragePermission();
        if (granted) {
          try {
            writtenFile = await _createTreeAndWrite(
              companyDirPath: companyDirPath,
              targetSubfolder: targetSubfolder,
              fileName: fileName,
              bytes: bytes,
            );
          } on FileSystemException {
            writtenFile = null;
          }
        }

        if (writtenFile == null) {
          usedFallback = true;
          final fallbackDir =
              await getExternalStorageDirectory() ??
              await getApplicationDocumentsDirectory();
          final fallbackCompanyPath = _storageConfig.resolveCompanyDirectoryPath(
            fallbackDir.path,
          );
          writtenFile = await _createTreeAndWrite(
            companyDirPath: fallbackCompanyPath,
            targetSubfolder: targetSubfolder,
            fileName: fileName,
            bytes: bytes,
          );
        }
      } else {
        rethrow;
      }
    }

    final actionPath = await _writeActionCacheCopy(
      bytes,
      fileName,
      fallbackPath: writtenFile.path,
    );

    return SavedExportOutcome(
      displayPath: writtenFile.path,
      actionFilePath: actionPath,
      fileName: fileName,
      format: format,
      usedFallback: usedFallback,
      intendedPath: usedFallback ? companyDirPath : null,
    );
  }

  Future<File> _createTreeAndWrite({
    required String companyDirPath,
    required String targetSubfolder,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final imagesDir = Directory(p.join(companyDirPath, 'Images'));
    final pdfDir = Directory(p.join(companyDirPath, 'PDF'));
    final csvDir = Directory(p.join(companyDirPath, 'CSV'));

    await imagesDir.create(recursive: true);
    await pdfDir.create(recursive: true);
    await csvDir.create(recursive: true);

    final outFile = File(p.join(companyDirPath, targetSubfolder, fileName));
    await outFile.writeAsBytes(bytes, flush: true);
    return outFile;
  }

  /// 2. الحفظ الحر في أي مكان يختاره المستخدم عبر نافذة النظام (Save As)
  /// يحمي من مسارات SAF الظاهرية (`/document/...`) على أندرويد.
  Future<SavedExportOutcome?> saveFreeLocation({
    required Uint8List bytes,
    required String fileName,
    required ExportFormat format,
  }) async {
    final picked = await FilePicker.saveFile(
      dialogTitle: 'save_file_dialog_title'.tr,
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: [format.queryValue],
      bytes: bytes,
    );

    if (picked == null || picked.toString().trim().isEmpty) {
      return null;
    }

    final raw = picked.toString().trim();
    final isContentUri = raw.startsWith('content://');
    final isAndroidVirtualDocPath = Platform.isAndroid &&
        !isContentUri &&
        (raw.startsWith('/document/') ||
            raw == '/document' ||
            raw.startsWith('/tree/'));

    String displayPath = raw;

    if (!isContentUri && !isAndroidVirtualDocPath) {
      final uri = Uri.tryParse(raw);
      final fsPath =
          (uri != null && uri.scheme == 'file') ? uri.toFilePath() : raw;
      try {
        final file = File(fsPath);
        if (!await file.parent.exists()) {
          await file.parent.create(recursive: true);
        }
        await file.writeAsBytes(bytes, flush: true);
        displayPath = file.path;
      } on FileSystemException {
        if (!Platform.isAndroid) rethrow;
        final fallbackDir =
            await getExternalStorageDirectory() ??
            await getApplicationDocumentsDirectory();
        final fallbackFile = File(
          p.join(
            fallbackDir.path,
            _storageConfig.sanitizedCompanyName,
            _storageConfig.subfolderForFormat(format),
            fileName,
          ),
        );
        await fallbackFile.parent.create(recursive: true);
        await fallbackFile.writeAsBytes(bytes, flush: true);
        displayPath = fallbackFile.path;
      }
    } else if (isAndroidVirtualDocPath) {
      displayPath = '$raw ($fileName)';
    }

    final actionPath = await _writeActionCacheCopy(
      bytes,
      fileName,
      fallbackPath:
          (isContentUri || isAndroidVirtualDocPath) ? null : displayPath,
    );

    return SavedExportOutcome(
      displayPath: displayPath,
      actionFilePath: actionPath,
      fileName: fileName,
      format: format,
    );
  }

  /// مشاركة نص تذكير مباشر (عبر واتساب أو أي تطبيق مراسلة)
  Future<void> shareTextMessage(String text, {String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject),
    );
  }

  /// مشاركة ملف PDF/صورة مرفقة مع رسالة تذكير جاهزة (مثالي لواتساب)
  Future<void> shareBytesWithText({
    required Uint8List bytes,
    required String fileName,
    required ExportFormat format,
    required String text,
  }) async {
    final path = await _writeActionCacheCopy(bytes, fileName);
    if (path.isEmpty) {
      await SharePlus.instance.share(ShareParams(text: text));
      return;
    }
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: resolveMimeType(format))],
        text: text,
      ),
    );
  }

  Future<String> _writeActionCacheCopy(
    Uint8List bytes,
    String fileName, {
    String? fallbackPath,
  }) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(p.join(tempDir.path, fileName));
      await tempFile.writeAsBytes(bytes, flush: true);
      return tempFile.path;
    } catch (_) {
      return fallbackPath ?? '';
    }
  }

  Future<void> openFile(SavedExportOutcome outcome) async {
    if (outcome.actionFilePath.isEmpty) return;
    await OpenFilex.open(
      outcome.actionFilePath,
      type: resolveMimeType(outcome.format),
    );
  }

  Future<void> shareFile(SavedExportOutcome outcome) async {
    if (outcome.actionFilePath.isEmpty) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            outcome.actionFilePath,
            mimeType: resolveMimeType(outcome.format),
          ),
        ],
        text: outcome.fileName,
      ),
    );
  }

  String resolveMimeType(ExportFormat format) {
    switch (format) {
      case ExportFormat.pdf:
        return 'application/pdf';
      case ExportFormat.csv:
        return 'text/csv';
      case ExportFormat.png:
        return 'image/png';
    }
  }
}
