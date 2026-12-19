import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/config/app_role_service.dart';
import '../../../../core/config/export_storage_config_service.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  void _handleRoleTap(BuildContext context, AppRole target) {
    if (target == AppRole.manager &&
        !controller.roleService.isManager &&
        controller.roleService.hasManagerPin) {
      final p = context.palette;
      final pinCtrl = TextEditingController();
      Get.dialog(
        AlertDialog(
          backgroundColor: p.surface,
          title: Text(
            'role_enter_pin_title'.tr,
            style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w800),
          ),
          content: TextField(
            controller: pinCtrl,
            obscureText: true,
            autofocus: true,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            style: TextStyle(color: p.textPrimary, fontSize: 18),
            decoration: InputDecoration(hintText: '****'),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text('action_close'.tr),
            ),
            ElevatedButton(
              onPressed: () async {
                final ok = await controller.switchRole(
                  target,
                  enteredPin: pinCtrl.text,
                );
                if (ok) Get.back();
              },
              child: Text('role_unlock_btn'.tr),
            ),
          ],
        ),
      );
    } else {
      controller.switchRole(target);
    }
  }

  void _showManagePinDialog(BuildContext context) {
    final p = context.palette;
    final hasPin = controller.roleService.hasManagerPin;
    final oldPinCtrl = TextEditingController();
    final newPinCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        backgroundColor: p.surface,
        title: Text(
          'role_pin_dialog_title'.tr,
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasPin) ...[
              TextField(
                controller: oldPinCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                style: TextStyle(color: p.textPrimary),
                decoration: InputDecoration(
                  hintText: 'role_current_pin_hint'.tr,
                ),
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: newPinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              style: TextStyle(color: p.textPrimary),
              decoration: InputDecoration(
                hintText: 'role_new_pin_hint'.tr,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('action_close'.tr),
          ),
          ElevatedButton(
            onPressed: () async {
              final ok = await controller.updateManagerPin(
                currentPin: oldPinCtrl.text,
                newPin: newPinCtrl.text,
              );
              if (ok) Get.back();
            },
            child: Text('st_save_qty_btn'.tr),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration(
    AppPalette p, {
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: p.background,
      hintText: hint,
      hintStyle: TextStyle(color: p.textSecondary, fontSize: 13.5),
      prefixIcon: Icon(icon, color: p.primary, size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        elevation: 0,
        title: Text(
          'settings_title'.tr,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // 0. Role & Permissions (RBAC) Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.primary.withAlpha(110)),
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
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.primary.withAlpha(28),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.admin_panel_settings_rounded,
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
                            'role_card_title'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'role_card_subtitle'.tr,
                            style: TextStyle(
                              color: p.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: p.border, height: 1),
                ),
                Obx(() {
                  final active = controller.roleService.activeRole.value;
                  return Row(
                    children: [
                      Expanded(
                        child: _SelectChip(
                          label: 'role_manager'.tr,
                          icon: Icons.shield_rounded,
                          selected: active == AppRole.manager,
                          onTap: () => _handleRoleTap(context, AppRole.manager),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SelectChip(
                          label: 'role_storekeeper'.tr,
                          icon: Icons.warehouse_rounded,
                          selected: active == AppRole.storekeeper,
                          onTap: () =>
                              _handleRoleTap(context, AppRole.storekeeper),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SelectChip(
                          label: 'role_sales_rep'.tr,
                          icon: Icons.badge_rounded,
                          selected: active == AppRole.salesRep,
                          onTap: () =>
                              _handleRoleTap(context, AppRole.salesRep),
                        ),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 14),
                Text(
                  'role_employee_name_label'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: controller.employeeNameCtrl,
                  cursorColor: p.primary,
                  style: TextStyle(color: p.textPrimary, fontSize: 14),
                  decoration: _fieldDecoration(
                    p,
                    hint: 'role_employee_name_hint'.tr,
                    icon: Icons.person_outline_rounded,
                  ),
                  onChanged: controller.updateEmployeeName,
                ),
                const SizedBox(height: 12),
                Obx(() {
                  final hasPin = controller.roleService.hasManagerPin;
                  return SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: hasPin ? p.success : p.primary,
                        side: BorderSide(
                          color: (hasPin ? p.success : p.primary).withAlpha(130),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      onPressed: () => _showManagePinDialog(context),
                      icon: Icon(
                        hasPin ? Icons.lock_rounded : Icons.lock_open_rounded,
                        size: 18,
                      ),
                      label: Text(
                        hasPin ? 'role_change_pin_btn'.tr : 'role_set_pin_btn'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 1. Export & Storage Organization Card
          Container(
            padding: const EdgeInsets.all(18),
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
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.primary.withAlpha(28),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.folder_copy_rounded,
                          color: p.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'export_settings_title'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'export_settings_subtitle'.tr,
                            style:
                                TextStyle(color: p.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Divider(color: p.border, height: 1),
                ),

                // Company Root Folder Name
                Text(
                  'company_folder_label'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.companyCtrl,
                  cursorColor: p.primary,
                  style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                  decoration: _fieldDecoration(
                    p,
                    hint: 'AccountantAgent',
                    icon: Icons.business_rounded,
                  ),
                  onChanged: controller.updateCompanyName,
                ),
                const SizedBox(height: 16),

                // Default Storage Target (Device / SD Card / Custom Disk)
                Text(
                  'default_storage_target_label'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final currentType =
                      controller.storageConfig.locationType.value;
                  return Row(
                    children: [
                      Expanded(
                        child: _SelectChip(
                          label: 'storage_device'.tr,
                          icon: Icons.smartphone_rounded,
                          selected: currentType == StorageLocationType.device,
                          onTap: () => controller
                              .selectStorageType(StorageLocationType.device),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SelectChip(
                          label: 'storage_sdcard'.tr,
                          icon: Icons.sd_storage_rounded,
                          selected: currentType == StorageLocationType.sdCard,
                          onTap: () => controller
                              .selectStorageType(StorageLocationType.sdCard),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SelectChip(
                          label: 'storage_disk'.tr,
                          icon: Icons.storage_rounded,
                          selected:
                              currentType == StorageLocationType.customDisk,
                          onTap: () => controller
                              .selectStorageType(StorageLocationType.customDisk),
                        ),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 10),

                // Browse Custom Folder / Disk Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.primary,
                      side: BorderSide(color: p.border),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    onPressed: controller.browseCustomDirectory,
                    icon: const Icon(Icons.folder_open_rounded, size: 19),
                    label: Text(
                      'browse_custom_folder_btn'.tr,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                if (Platform.isAndroid) ...[
                  const SizedBox(height: 10),
                  Obx(() {
                    final granted = controller
                        .storageConfig.hasAndroidStoragePermission.value;
                    final accent = granted ? p.success : p.warning;
                    return InkWell(
                      onTap: controller.requestStoragePermission,
                      borderRadius: BorderRadius.circular(13),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withAlpha(22),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: accent.withAlpha(110)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              granted
                                  ? Icons.verified_user_rounded
                                  : Icons.security_rounded,
                              size: 18,
                              color: accent,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                granted
                                    ? 'storage_perm_active_label'.tr
                                    : 'storage_perm_grant_btn'.tr,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13,
                              color: accent,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 12),

                // Live Auto-Folder Hierarchy Preview
                Obx(() {
                  final previewRoot =
                      controller.storageConfig.resolvedPreviewPath.value;
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'auto_folder_tree_title'.tr,
                          style: TextStyle(
                            color: p.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$previewRoot/\n   ├── Images  (PNG)\n   ├── PDF     (PDF)\n   └── CSV     (CSV)',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11.5,
                            fontFamily: 'monospace',
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),

                // Default Save Mode Behavior (Ask Every Time / Always Auto / Always Free)
                Text(
                  'export_behavior_label'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final behavior =
                      controller.storageConfig.exportBehavior.value;
                  return Row(
                    children: [
                      Expanded(
                        child: _SelectChip(
                          label: 'behavior_ask'.tr,
                          selected:
                              behavior == DefaultExportBehavior.askEveryTime,
                          onTap: () => controller.storageConfig
                              .setExportBehavior(
                                  DefaultExportBehavior.askEveryTime),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SelectChip(
                          label: 'behavior_auto'.tr,
                          selected:
                              behavior == DefaultExportBehavior.alwaysAuto,
                          onTap: () => controller.storageConfig
                              .setExportBehavior(
                                  DefaultExportBehavior.alwaysAuto),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SelectChip(
                          label: 'behavior_free'.tr,
                          selected:
                              behavior == DefaultExportBehavior.alwaysFree,
                          onTap: () => controller.storageConfig
                              .setExportBehavior(
                                  DefaultExportBehavior.alwaysFree),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Appearance & Language Card
          Container(
            padding: const EdgeInsets.all(18),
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
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.primary.withAlpha(28),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.palette_rounded,
                          color: p.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'appearance_card_title'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'appearance_card_subtitle'.tr,
                            style:
                                TextStyle(color: p.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Divider(color: p.border, height: 1),
                ),

                Text(
                  'theme_section'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 10),
                Obx(() {
                  final isDark = controller.preferences.isDarkTheme.value;
                  return Row(
                    children: [
                      Expanded(
                        child: _ThemePreviewCard(
                          label: 'theme_dark_orange'.tr,
                          bgPreview: const Color(0xFF0A0A0D),
                          cardPreview: const Color(0xFF18181F),
                          accentPreview: const Color(0xFFF97316),
                          selected: isDark,
                          onTap: () => controller.preferences.setDarkTheme(true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ThemePreviewCard(
                          label: 'theme_light_orange'.tr,
                          bgPreview: const Color(0xFFF6F6F9),
                          cardPreview: const Color(0xFFFFFFFF),
                          accentPreview: const Color(0xFFF97316),
                          selected: !isDark,
                          onTap: () =>
                              controller.preferences.setDarkTheme(false),
                        ),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 18),

                Text(
                  'language_section'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 10),
                Obx(() {
                  final isAr = controller.preferences.isArabic;
                  return Row(
                    children: [
                      Expanded(
                        child: _SelectChip(
                          label: 'lang_arabic'.tr,
                          icon: Icons.translate_rounded,
                          selected: isAr,
                          onTap: () => controller.preferences.setLanguage('ar'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SelectChip(
                          label: 'lang_english'.tr,
                          icon: Icons.language_rounded,
                          selected: !isAr,
                          onTap: () => controller.preferences.setLanguage('en'),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 3. Server Connection Card
          Container(
            padding: const EdgeInsets.all(18),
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
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.primary.withAlpha(28),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child:
                          Icon(Icons.lan_rounded, color: p.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'lan_card_title'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'lan_card_subtitle'.tr,
                            style:
                                TextStyle(color: p.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Divider(color: p.border, height: 1),
                ),
                Text(
                  'erp_source_label'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() => Row(
                      children: [
                        Expanded(
                          child: _SelectChip(
                            label: 'erp_idari'.tr,
                            selected: controller.selectedSource.value == 'idari',
                            onTap: () =>
                                controller.selectedSource.value = 'idari',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SelectChip(
                            label: 'erp_ameen'.tr,
                            selected: controller.selectedSource.value == 'ameen',
                            onTap: () =>
                                controller.selectedSource.value = 'ameen',
                          ),
                        ),
                      ],
                    )),
                const SizedBox(height: 16),
                Text(
                  'server_ip_label'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.hostCtrl,
                  keyboardType: TextInputType.url,
                  textDirection: TextDirection.ltr,
                  cursorColor: p.primary,
                  style: TextStyle(color: p.textPrimary, fontSize: 15),
                  decoration: _fieldDecoration(
                    p,
                    hint: '192.168.43.51',
                    icon: Icons.computer_rounded,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'server_port_label'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.portCtrl,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  cursorColor: p.primary,
                  style: TextStyle(color: p.textPrimary, fontSize: 15),
                  decoration: _fieldDecoration(
                    p,
                    hint: '8085',
                    icon: Icons.numbers_rounded,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'server_api_key_label'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() => TextField(
                      controller: controller.apiKeyCtrl,
                      obscureText: controller.obscureApiKey.value,
                      textDirection: TextDirection.ltr,
                      cursorColor: p.primary,
                      style: TextStyle(color: p.textPrimary, fontSize: 15),
                      decoration: _fieldDecoration(
                        p,
                        hint: 'server_api_key_hint'.tr,
                        icon: Icons.vpn_key_rounded,
                      ).copyWith(
                        suffixIcon: IconButton(
                          onPressed: controller.toggleApiKeyVisibility,
                          icon: Icon(
                            controller.obscureApiKey.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: p.textSecondary,
                            size: 20,
                          ),
                        ),
                      ),
                    )),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: Obx(() => ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.primary,
                          foregroundColor: p.onPrimary,
                          disabledBackgroundColor: p.primary.withAlpha(110),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: controller.isTesting.value
                            ? null
                            : controller.saveAndTest,
                        icon: controller.isTesting.value
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: p.onPrimary,
                                ),
                              )
                            : const Icon(Icons.wifi_tethering_rounded, size: 20),
                        label: Text(
                          controller.isTesting.value
                              ? 'testing_connection'.tr
                              : 'save_and_test'.tr,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: Obx(() => OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: p.primary,
                          side: BorderSide(color: p.border),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed:
                            controller.isSyncing.value ? null : controller.syncNow,
                        icon: controller.isSyncing.value
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: p.primary,
                                ),
                              )
                            : const Icon(Icons.sync_rounded, size: 20),
                        label: Text(
                          controller.isSyncing.value
                              ? 'syncing_now'.tr
                              : 'manual_sync'.tr,
                          style: const TextStyle(
                              fontSize: 14.5, fontWeight: FontWeight.w700),
                        ),
                      )),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 3b. Financial Radar Settings Card
          Container(
            padding: const EdgeInsets.all(18),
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
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.danger.withAlpha(26),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.radar_rounded,
                        color: p.danger,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'radar_settings_title'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'radar_settings_subtitle'.tr,
                            style: TextStyle(
                              color: p.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: p.border, height: 1),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'radar_discount_threshold_label'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: controller.radarDiscountCtrl,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            cursorColor: p.primary,
                            style: TextStyle(color: p.textPrimary, fontSize: 14),
                            decoration: _fieldDecoration(
                              p,
                              hint: '10',
                              icon: Icons.percent_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'radar_unposted_threshold_label'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: controller.radarUnpostedHoursCtrl,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            cursorColor: p.primary,
                            style: TextStyle(color: p.textPrimary, fontSize: 14),
                            decoration: _fieldDecoration(
                              p,
                              hint: '24',
                              icon: Icons.schedule_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'radar_stagnant_days_label'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: controller.radarStagnantDaysCtrl,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            cursorColor: p.primary,
                            style: TextStyle(color: p.textPrimary, fontSize: 14),
                            decoration: _fieldDecoration(
                              p,
                              hint: '30',
                              icon: Icons.calendar_today_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'radar_min_balance_label'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: controller.radarMinBalanceCtrl,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            cursorColor: p.primary,
                            style: TextStyle(color: p.textPrimary, fontSize: 14),
                            decoration: _fieldDecoration(
                              p,
                              hint: '1',
                              icon: Icons.account_balance_wallet_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: Obx(() => ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.primary,
                          foregroundColor: p.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: controller.isSavingRadar.value
                            ? null
                            : controller.saveRadarSettings,
                        icon: controller.isSavingRadar.value
                            ? SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: p.onPrimary,
                                ),
                              )
                            : const Icon(Icons.save_rounded, size: 19),
                        label: Text(
                          'radar_save_btn'.tr,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 4. Local Offline Storage Card
          Container(
            padding: const EdgeInsets.all(18),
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
            child: Obx(() {
              final isOffline = controller.localDb.isOffline.value;
              final lastSync = controller.localDb.lastSyncedAt.value;
              final lastSyncText = lastSync != null
                  ? AppFormatters.dateTime(lastSync.toIso8601String())
                  : 'cache_never_synced'.tr;
              final statusColor = isOffline ? p.warning : p.success;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: p.primary.withAlpha(28),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.storage_rounded,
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
                              'local_cache_card_title'.tr,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'local_cache_card_subtitle'.tr,
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withAlpha(28),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: statusColor.withAlpha(100)),
                        ),
                        child: Text(
                          isOffline ? 'status_offline'.tr : 'status_online'.tr,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Divider(color: p.border, height: 1),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 16,
                        color: p.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'offline_last_sync'.trParams({'time': lastSyncText}),
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _CacheCountTile(
                          label: 'nav_materials'.tr,
                          count: controller.localDb.cachedMaterialsCount.value,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CacheCountTile(
                          label: 'nav_customers'.tr,
                          count: controller.localDb.cachedCustomersCount.value,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CacheCountTile(
                          label: 'nav_invoices'.tr,
                          count: controller.localDb.cachedInvoicesCount.value,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.danger,
                        side: BorderSide(color: p.danger.withAlpha(110)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      onPressed: controller.isClearingCache.value
                          ? null
                          : controller.clearCurrentSourceCache,
                      icon: controller.isClearingCache.value
                          ? SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: p.danger,
                              ),
                            )
                          : const Icon(Icons.delete_sweep_rounded, size: 19),
                      label: Text(
                        'clear_cache_btn'.tr,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),

          const SizedBox(height: 16),

          // 5. Status Result Banner
          Obx(() {
            if (controller.statusMessage.value.isEmpty) {
              return const SizedBox.shrink();
            }
            final ok = controller.isSuccess.value;
            final color = ok ? p.success : p.danger;

            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withAlpha(22),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withAlpha(95)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    ok
                        ? Icons.check_circle_rounded
                        : Icons.error_outline_rounded,
                    color: color,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      controller.statusMessage.value,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  final String label;
  final Color bgPreview;
  final Color cardPreview;
  final Color accentPreview;
  final bool selected;
  final VoidCallback onTap;

  const _ThemePreviewCard({
    required this.label,
    required this.bgPreview,
    required this.cardPreview,
    required this.accentPreview,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:
              selected ? p.primary.withAlpha(p.isDark ? 30 : 20) : p.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? p.primary : p.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 54,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgPreview,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.withAlpha(70)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 24,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accentPreview,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: accentPreview.withAlpha(180),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    height: 20,
                    decoration: BoxDecoration(
                      color: cardPreview,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: accentPreview.withAlpha(80)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (selected) ...[
                  Icon(Icons.check_circle_rounded, color: p.primary, size: 15),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? p.primary : p.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _SelectChip({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color:
              selected ? p.primary.withAlpha(p.isDark ? 34 : 22) : p.background,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? p.primary : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 16, color: selected ? p.primary : p.textSecondary),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected ? p.primary : p.textSecondary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CacheCountTile extends StatelessWidget {
  final String label;
  final int count;

  const _CacheCountTile({
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: p.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: p.primary,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
