import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../controllers/stocktake_controller.dart';

/// Camera Barcode Scanner for Smart Stocktake.
/// Supports two modes:
/// 1) Continuous Rapid Mode: stays open while scanning multiple items across shelves (+1 per scan).
/// 2) Single Scan Mode: scans one barcode and returns it via Get.back(result: code).
class BarcodeScannerView extends StatefulWidget {
  const BarcodeScannerView({super.key});

  @override
  State<BarcodeScannerView> createState() => _BarcodeScannerViewState();
}

class _BarcodeScannerViewState extends State<BarcodeScannerView> {
  final MobileScannerController _scannerCtrl = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );

  late bool _continuousMode;
  bool _returningSingle = false;
  String? _lastCode;
  DateTime? _lastScanAt;

  String _statusMessage = '';
  bool _statusIsSuccess = true;
  int _sessionScansCount = 0;

  StocktakeController get _stocktakeCtrl => Get.find<StocktakeController>();

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is Map && arg['continuous'] is bool) {
      _continuousMode = arg['continuous'] as bool;
    } else {
      _continuousMode = _stocktakeCtrl.rapidIncrementMode.value;
    }
    _stocktakeCtrl.ensureCatalogLoaded();
  }

  @override
  void dispose() {
    _scannerCtrl.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_returningSingle) return;

    String? rawCode;
    for (final barcode in capture.barcodes) {
      final candidate = barcode.rawValue?.trim();
      if (candidate != null && candidate.isNotEmpty) {
        rawCode = candidate;
        break;
      }
    }
    if (rawCode == null || rawCode.isEmpty) return;

    final now = DateTime.now();
    // Cooldown to prevent duplicate scans while holding camera on same label
    if (_lastCode == rawCode &&
        _lastScanAt != null &&
        now.difference(_lastScanAt!).inMilliseconds < 1500) {
      return;
    }
    // Brief global throttle between different items
    if (_lastScanAt != null &&
        now.difference(_lastScanAt!).inMilliseconds < 650) {
      return;
    }

    _lastCode = rawCode;
    _lastScanAt = now;

    if (!_continuousMode) {
      _returningSingle = true;
      HapticFeedback.mediumImpact();
      await _scannerCtrl.stop();
      if (mounted) {
        Get.back(result: rawCode);
      }
      return;
    }

    // Continuous Rapid Mode: match & increment immediately inside active stocktake
    final matches = _stocktakeCtrl.findCatalogMatches(rawCode);
    if (matches.length == 1) {
      final mat = matches.first;
      await _stocktakeCtrl.addOrIncrementScannedMaterial(mat);
      HapticFeedback.mediumImpact();

      final active = _stocktakeCtrl.activeSession.value;
      final item = active?.items.firstWhereOrNull(
        (i) => i.materialGuid == mat.guid,
      );
      final actualTxt = item != null ? AppFormatters.number(item.actualQty) : '1';
      final sysTxt = AppFormatters.number(mat.stockQty);

      if (mounted) {
        setState(() {
          _sessionScansCount++;
          _statusIsSuccess = true;
          _statusMessage =
              '✓ ${mat.name}  ($actualTxt / $sysTxt ${mat.unit})';
        });
      }
    } else if (matches.isEmpty) {
      HapticFeedback.heavyImpact();
      if (mounted) {
        setState(() {
          _statusIsSuccess = false;
          _statusMessage = 'st_not_found_body'.trParams({'code': rawCode!});
        });
      }
    } else {
      // Multiple matches: return code to let user pick from bottom sheet
      _returningSingle = true;
      HapticFeedback.mediumImpact();
      await _scannerCtrl.stop();
      if (mounted) {
        Get.back(result: rawCode);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Live Camera Feed
          MobileScanner(
            controller: _scannerCtrl,
            onDetect: _onDetect,
            errorBuilder: (context, error) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.no_photography_rounded,
                          size: 44,
                          color: p.danger,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'st_cam_error_title'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          error.errorDetails?.message ?? 'st_cam_error_body'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton(
                              onPressed: () => Get.back(),
                              child: Text('action_close'.tr),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              onPressed: () => openAppSettings(),
                              icon: const Icon(Icons.settings_rounded, size: 18),
                              label: Text('storage_open_permissions_btn'.tr),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // 2. Viewfinder Reticle Overlay
          IgnorePointer(
            child: Center(
              child: Container(
                width: 270,
                height: 170,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _statusMessage.isEmpty
                        ? p.primary
                        : (_statusIsSuccess ? p.success : p.danger),
                    width: 3,
                  ),
                ),
                child: Center(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    color: p.primary.withAlpha(200),
                  ),
                ),
              ),
            ),
          ),

          // 3. Top Control Bar (Close, Torch, Switch Camera)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  _CircleCamBtn(
                    icon: Icons.close_rounded,
                    tooltip: 'action_close'.tr,
                    onTap: () => Get.back(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(155),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withAlpha(40)),
                      ),
                      child: Text(
                        _sessionScansCount > 0
                            ? '${'st_cam_title'.tr} ($_sessionScansCount)'
                            : 'st_cam_title'.tr,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ValueListenableBuilder<MobileScannerState>(
                    valueListenable: _scannerCtrl,
                    builder: (context, state, _) {
                      final isOn = state.torchState == TorchState.on;
                      final unavailable =
                          state.torchState == TorchState.unavailable;
                      if (unavailable) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _CircleCamBtn(
                          icon: isOn
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          iconColor: isOn ? p.primary : Colors.white,
                          tooltip: 'st_cam_torch'.tr,
                          onTap: () => _scannerCtrl.toggleTorch(),
                        ),
                      );
                    },
                  ),
                  _CircleCamBtn(
                    icon: Icons.cameraswitch_rounded,
                    tooltip: 'st_cam_switch'.tr,
                    onTap: () => _scannerCtrl.switchCamera(),
                  ),
                ],
              ),
            ),
          ),

          // 4. Bottom Mode Switcher & Live Scan Feedback
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_statusMessage.isNotEmpty)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: (_statusIsSuccess ? p.success : p.danger)
                              .withAlpha(230),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _statusMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(185),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.white.withAlpha(40)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'st_cam_hint'.tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withAlpha(220),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _CamModeChip(
                                  label: 'st_cam_mode_continuous'.tr,
                                  selected: _continuousMode,
                                  accent: p.primary,
                                  onTap: () =>
                                      setState(() => _continuousMode = true),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _CamModeChip(
                                  label: 'st_cam_mode_single'.tr,
                                  selected: !_continuousMode,
                                  accent: p.info,
                                  onTap: () =>
                                      setState(() => _continuousMode = false),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleCamBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color iconColor;
  final VoidCallback onTap;

  const _CircleCamBtn({
    required this.icon,
    required this.tooltip,
    this.iconColor = Colors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(165),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withAlpha(55)),
          ),
          child: Icon(icon, color: iconColor, size: 21),
        ),
      ),
    );
  }
}

class _CamModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _CamModeChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? accent : Colors.white.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : Colors.white.withAlpha(45),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
