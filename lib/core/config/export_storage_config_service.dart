import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/export/domain/entities/export_format.dart';

enum StorageLocationType {
  device('device'),
  sdCard('sd_card'),
  customDisk('custom_disk');

  final String key;
  const StorageLocationType(this.key);

  static StorageLocationType fromKey(String? raw) {
    return StorageLocationType.values.firstWhere(
      (e) => e.key == raw,
      orElse: () => StorageLocationType.device,
    );
  }
}

enum DefaultExportBehavior {
  askEveryTime('ask'),
  alwaysAuto('auto'),
  alwaysFree('free');

  final String key;
  const DefaultExportBehavior(this.key);

  static DefaultExportBehavior fromKey(String? raw) {
    return DefaultExportBehavior.values.firstWhere(
      (e) => e.key == raw,
      orElse: () => DefaultExportBehavior.askEveryTime,
    );
  }
}

class DirectoryPickResult {
  final String basePath;
  final String companyTreePath;
  final bool writable;
  final String? errorMessage;

  const DirectoryPickResult({
    required this.basePath,
    required this.companyTreePath,
    required this.writable,
    this.errorMessage,
  });
}

class ExportStorageConfigService extends GetxService {
  static const String _locationTypeKey = 'export_location_type';
  static const String _customPathKey = 'export_custom_path';
  static const String _sdCardCustomPathKey = 'export_sdcard_custom_path';
  static const String _companyNameKey = 'export_company_name';
  static const String _behaviorKey = 'export_default_behavior';

  static const String defaultCompanyName = 'AccountantAgent';

  final Rx<StorageLocationType> locationType = StorageLocationType.device.obs;
  final RxString customDiskPath = ''.obs;
  final RxString sdCardCustomPath = ''.obs;
  final RxString detectedSdCardPath = ''.obs;
  final RxString resolvedPreviewPath = ''.obs;
  final RxString companyName = defaultCompanyName.obs;
  final Rx<DefaultExportBehavior> exportBehavior =
      DefaultExportBehavior.askEveryTime.obs;
  final RxBool hasAndroidStoragePermission = true.obs;

  late final SharedPreferences _prefs;

  Future<ExportStorageConfigService> init() async {
    _prefs = await SharedPreferences.getInstance();
    locationType.value = StorageLocationType.fromKey(
      _prefs.getString(_locationTypeKey),
    );
    customDiskPath.value = normalizePickedDirectoryPath(
      _prefs.getString(_customPathKey) ?? '',
    );
    sdCardCustomPath.value = normalizePickedDirectoryPath(
      _prefs.getString(_sdCardCustomPathKey) ?? '',
    );
    companyName.value = _prefs.getString(_companyNameKey) ?? defaultCompanyName;
    exportBehavior.value = DefaultExportBehavior.fromKey(
      _prefs.getString(_behaviorKey),
    );

    await checkAndroidStoragePermission();
    await detectSdCard();
    await refreshPreviewPath();
    return this;
  }

  String get sanitizedCompanyName {
    final cleaned = companyName.value
        .trim()
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ');
    return cleaned.isEmpty ? defaultCompanyName : cleaned;
  }

  /// Normalizes Android SAF / tree / file URIs returned by FilePicker.getDirectoryPath
  /// into direct filesystem paths like `/storage/emulated/0/...` or `/storage/XXXX-XXXX/...`.
  String normalizePickedDirectoryPath(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) return '';

    String decoded;
    try {
      decoded = Uri.decodeFull(trimmed);
    } catch (_) {
      decoded = trimmed;
    }

    if (decoded.startsWith('file://')) {
      try {
        decoded = Uri.parse(decoded).toFilePath();
      } catch (_) {}
    }

    if (Platform.isAndroid) {
      // Handle content://com.android.externalstorage.documents/tree/primary:Documents/MyFolder
      // or /tree/primary:Documents/MyFolder or /document/primary:Documents/MyFolder
      final treeMatch = RegExp(r'(?:tree|document)/([^/]+?):(.*)$').firstMatch(decoded);
      if (treeMatch != null) {
        final volume = treeMatch.group(1) ?? '';
        final sub = (treeMatch.group(2) ?? '').replaceAll(RegExp(r'^/+'), '');
        if (volume.toLowerCase() == 'primary') {
          decoded = sub.isEmpty
              ? '/storage/emulated/0'
              : '/storage/emulated/0/$sub';
        } else if (volume.isNotEmpty) {
          decoded = sub.isEmpty ? '/storage/$volume' : '/storage/$volume/$sub';
        }
      }
    }

    // Remove trailing slash/backslash (unless root like "/" or "C:\")
    if (decoded.length > 3 &&
        (decoded.endsWith('/') || decoded.endsWith('\\'))) {
      decoded = decoded.substring(0, decoded.length - 1);
    }
    return decoded;
  }

  Future<bool> checkAndroidStoragePermission() async {
    if (!Platform.isAndroid) {
      hasAndroidStoragePermission.value = true;
      return true;
    }
    try {
      final manage = await Permission.manageExternalStorage.isGranted;
      if (manage) {
        hasAndroidStoragePermission.value = true;
        return true;
      }
      final legacy = await Permission.storage.isGranted;
      hasAndroidStoragePermission.value = legacy;
      return legacy;
    } catch (_) {
      hasAndroidStoragePermission.value = false;
      return false;
    }
  }

  Future<bool> requestAndroidStoragePermission() async {
    if (!Platform.isAndroid) {
      hasAndroidStoragePermission.value = true;
      return true;
    }

    if (await checkAndroidStoragePermission()) {
      return true;
    }

    try {
      // Android 11+ (API 30+): All Files Access allows direct writing to chosen folders
      final manageStatus = await Permission.manageExternalStorage.request();
      if (manageStatus.isGranted) {
        hasAndroidStoragePermission.value = true;
        return true;
      }
    } catch (_) {}

    try {
      // Android 10 and below fallback
      final storageStatus = await Permission.storage.request();
      if (storageStatus.isGranted) {
        hasAndroidStoragePermission.value = true;
        return true;
      }
    } catch (_) {}

    hasAndroidStoragePermission.value = false;
    return false;
  }

  Future<void> openSystemPermissionSettings() async {
    await openAppSettings();
  }

  /// Avoids duplicating company folder name if user already selected a folder named like the company.
  String resolveCompanyDirectoryPath(String basePath) {
    final cleanedBase = normalizePickedDirectoryPath(basePath);
    final company = sanitizedCompanyName;
    if (p.basename(cleanedBase).toLowerCase() == company.toLowerCase()) {
      return cleanedBase;
    }
    return p.join(cleanedBase, company);
  }

  /// Creates Company/{Images, PDF, CSV} and runs a real write/delete probe to verify write access.
  Future<DirectoryPickResult> verifyAndPrepareCompanyTree(
    String basePath,
  ) async {
    final normalizedBase = normalizePickedDirectoryPath(basePath);
    final companyPath = resolveCompanyDirectoryPath(normalizedBase);
    try {
      final imagesDir = Directory(p.join(companyPath, 'Images'));
      final pdfDir = Directory(p.join(companyPath, 'PDF'));
      final csvDir = Directory(p.join(companyPath, 'CSV'));

      await imagesDir.create(recursive: true);
      await pdfDir.create(recursive: true);
      await csvDir.create(recursive: true);

      final probe = File(p.join(pdfDir.path, '.aa_write_probe'));
      await probe.writeAsString('ok', flush: true);
      if (await probe.exists()) {
        await probe.delete();
      }

      if (Platform.isAndroid) {
        hasAndroidStoragePermission.value = true;
      }

      return DirectoryPickResult(
        basePath: normalizedBase,
        companyTreePath: companyPath,
        writable: true,
      );
    } catch (e) {
      return DirectoryPickResult(
        basePath: normalizedBase,
        companyTreePath: companyPath,
        writable: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> setCompanyName(String name) async {
    final trimmed = name.trim();
    companyName.value = trimmed.isEmpty ? defaultCompanyName : trimmed;
    await _prefs.setString(_companyNameKey, companyName.value);
    await refreshPreviewPath();
  }

  Future<void> setLocationType(StorageLocationType type) async {
    locationType.value = type;
    await _prefs.setString(_locationTypeKey, type.key);
    await refreshPreviewPath();
  }

  Future<void> setExportBehavior(DefaultExportBehavior behavior) async {
    exportBehavior.value = behavior;
    await _prefs.setString(_behaviorKey, behavior.key);
  }

  Future<DirectoryPickResult?> pickDirectoryForCurrentType() async {
    if (Platform.isAndroid) {
      await requestAndroidStoragePermission();
    }

    final rawSelected = await FilePicker.getDirectoryPath(
      dialogTitle: 'pick_folder_dialog_title'.tr,
    );
    if (rawSelected == null || rawSelected.trim().isEmpty) return null;

    final selected = normalizePickedDirectoryPath(rawSelected);
    if (selected.isEmpty) return null;

    if (locationType.value == StorageLocationType.sdCard) {
      sdCardCustomPath.value = selected;
      await _prefs.setString(_sdCardCustomPathKey, selected);
    } else {
      locationType.value = StorageLocationType.customDisk;
      customDiskPath.value = selected;
      await _prefs.setString(
        _locationTypeKey,
        StorageLocationType.customDisk.key,
      );
      await _prefs.setString(_customPathKey, selected);
    }

    await refreshPreviewPath();
    return verifyAndPrepareCompanyTree(selected);
  }

  Future<void> detectSdCard() async {
    if (!Platform.isAndroid) {
      detectedSdCardPath.value = '';
      return;
    }
    try {
      final dirs = await getExternalStorageDirectories();
      if (dirs != null) {
        for (final d in dirs) {
          final pathStr = d.path;
          if (!pathStr.contains('/emulated/0') && pathStr.startsWith('/storage/')) {
            final segments = pathStr.split('/');
            if (segments.length >= 3) {
              final sdRoot = '/${segments[1]}/${segments[2]}';
              if (await Directory(sdRoot).exists()) {
                detectedSdCardPath.value = sdRoot;
                return;
              }
            }
            detectedSdCardPath.value = pathStr;
            return;
          }
        }
      }
    } catch (_) {}
    detectedSdCardPath.value = '';
  }

  Future<String> resolveBaseDirectory() async {
    switch (locationType.value) {
      case StorageLocationType.sdCard:
        if (sdCardCustomPath.value.isNotEmpty) {
          return sdCardCustomPath.value;
        }
        if (detectedSdCardPath.value.isNotEmpty) {
          return detectedSdCardPath.value;
        }
        return _resolveDeviceDefaultBase();

      case StorageLocationType.customDisk:
        if (customDiskPath.value.isNotEmpty) {
          return customDiskPath.value;
        }
        return _resolveDeviceDefaultBase();

      case StorageLocationType.device:
        return _resolveDeviceDefaultBase();
    }
  }

  Future<String> _resolveDeviceDefaultBase() async {
    if (Platform.isWindows) {
      final docs = await getApplicationDocumentsDirectory();
      return docs.path;
    }
    if (Platform.isAndroid) {
      final dl = Directory('/storage/emulated/0/Download');
      if (await dl.exists()) return dl.path;
      final ext = await getExternalStorageDirectory();
      if (ext != null) return ext.path;
    }
    final docs = await getApplicationDocumentsDirectory();
    return docs.path;
  }

  String subfolderForFormat(ExportFormat format) {
    switch (format) {
      case ExportFormat.png:
        return 'Images';
      case ExportFormat.pdf:
        return 'PDF';
      case ExportFormat.csv:
        return 'CSV';
    }
  }

  Future<void> refreshPreviewPath() async {
    final base = await resolveBaseDirectory();
    resolvedPreviewPath.value = resolveCompanyDirectoryPath(base);
  }
}
