import 'package:flutter/material.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color primary;
  final Color primarySoft;
  final Color primaryDeep;
  final Color onPrimary;
  final Color textPrimary;
  final Color textSecondary;
  final Color success;
  final Color danger;
  final Color warning;
  final Color info;
  final Color violet;
  final List<Color> heroGradient;
  final Color heroText;
  final Color heroSubtext;
  final Color heroPanelBg;
  final Color heroPanelBorder;
  final Color shadowColor;
  final bool isDark;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.primary,
    required this.primarySoft,
    required this.primaryDeep,
    required this.onPrimary,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.danger,
    required this.warning,
    required this.info,
    required this.violet,
    required this.heroGradient,
    required this.heroText,
    required this.heroSubtext,
    required this.heroPanelBg,
    required this.heroPanelBorder,
    required this.shadowColor,
    required this.isDark,
  });

  List<Color> get chartPalette => [
        primary,
        info,
        success,
        violet,
        danger,
        warning,
      ];

  /// ثيم الأسود والأورنج (Obsidian Black & Vibrant Orange)
  static const AppPalette darkOrange = AppPalette(
    background: Color(0xFF0A0A0D),
    surface: Color(0xFF141419),
    surfaceElevated: Color(0xFF1D1D24),
    border: Color(0xFF282832),
    primary: Color(0xFFF97316),
    primarySoft: Color(0xFFFB923C),
    primaryDeep: Color(0xFFEA580C),
    onPrimary: Color(0xFF0A0A0D),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFA1A1AA),
    success: Color(0xFF22C55E),
    danger: Color(0xFFFB7185),
    warning: Color(0xFFFBBF24),
    info: Color(0xFF38BDF8),
    violet: Color(0xFFA78BFA),
    heroGradient: [
      Color(0xFF1A1412),
      Color(0xFF3B1A08),
      Color(0xFFC2410C),
    ],
    heroText: Color(0xFFFFFFFF),
    heroSubtext: Color(0xFFFED7AA),
    heroPanelBg: Color(0x990A0A0D),
    heroPanelBorder: Color(0x38FB923C),
    shadowColor: Color(0x66000000),
    isDark: true,
  );

  /// ثيم الأبيض والأورنج (Crisp White & Vibrant Orange)
  static const AppPalette lightOrange = AppPalette(
    background: Color(0xFFF6F6F9),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFF7ED),
    border: Color(0xFFE4E4EB),
    primary: Color(0xFFF97316),
    primarySoft: Color(0xFFEA580C),
    primaryDeep: Color(0xFFC2410C),
    onPrimary: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF18181B),
    textSecondary: Color(0xFF64748B),
    success: Color(0xFF16A34A),
    danger: Color(0xFFE11D48),
    warning: Color(0xFFD97706),
    info: Color(0xFF0284C7),
    violet: Color(0xFF7C3AED),
    heroGradient: [
      Color(0xFFEA580C),
      Color(0xFFF97316),
      Color(0xFFFB923C),
    ],
    heroText: Color(0xFFFFFFFF),
    heroSubtext: Color(0xFFFFEDD5),
    heroPanelBg: Color(0x33000000),
    heroPanelBorder: Color(0x4DFFFFFF),
    shadowColor: Color(0x140F172A),
    isDark: false,
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? primary,
    Color? primarySoft,
    Color? primaryDeep,
    Color? onPrimary,
    Color? textPrimary,
    Color? textSecondary,
    Color? success,
    Color? danger,
    Color? warning,
    Color? info,
    Color? violet,
    List<Color>? heroGradient,
    Color? heroText,
    Color? heroSubtext,
    Color? heroPanelBg,
    Color? heroPanelBorder,
    Color? shadowColor,
    bool? isDark,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      primaryDeep: primaryDeep ?? this.primaryDeep,
      onPrimary: onPrimary ?? this.onPrimary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      violet: violet ?? this.violet,
      heroGradient: heroGradient ?? this.heroGradient,
      heroText: heroText ?? this.heroText,
      heroSubtext: heroSubtext ?? this.heroSubtext,
      heroPanelBg: heroPanelBg ?? this.heroPanelBg,
      heroPanelBorder: heroPanelBorder ?? this.heroPanelBorder,
      shadowColor: shadowColor ?? this.shadowColor,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      primaryDeep: Color.lerp(primaryDeep, other.primaryDeep, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      violet: Color.lerp(violet, other.violet, t)!,
      heroGradient: List.generate(
        heroGradient.length,
        (i) => Color.lerp(heroGradient[i], other.heroGradient[i], t)!,
      ),
      heroText: Color.lerp(heroText, other.heroText, t)!,
      heroSubtext: Color.lerp(heroSubtext, other.heroSubtext, t)!,
      heroPanelBg: Color.lerp(heroPanelBg, other.heroPanelBg, t)!,
      heroPanelBorder: Color.lerp(heroPanelBorder, other.heroPanelBorder, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.darkOrange;
}
