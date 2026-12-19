import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferencesService extends GetxService {
  static const String _themeKey = 'app_theme_dark_orange';
  static const String _localeKey = 'app_locale_code';

  final RxBool isDarkTheme = true.obs;
  final RxString languageCode = 'ar'.obs;

  late final SharedPreferences _prefs;

  Future<AppPreferencesService> init() async {
    _prefs = await SharedPreferences.getInstance();
    isDarkTheme.value = _prefs.getBool(_themeKey) ?? true;
    languageCode.value = _prefs.getString(_localeKey) ?? 'ar';
    return this;
  }

  ThemeMode get themeMode =>
      isDarkTheme.value ? ThemeMode.dark : ThemeMode.light;

  Locale get locale => Locale(languageCode.value);

  bool get isArabic => languageCode.value == 'ar';

  Future<void> setDarkTheme(bool dark) async {
    isDarkTheme.value = dark;
    await _prefs.setBool(_themeKey, dark);
    Get.changeThemeMode(themeMode);
  }

  Future<void> toggleTheme() => setDarkTheme(!isDarkTheme.value);

  Future<void> setLanguage(String code) async {
    final normalized = code.toLowerCase() == 'en' ? 'en' : 'ar';
    languageCode.value = normalized;
    await _prefs.setString(_localeKey, normalized);
    Get.updateLocale(Locale(normalized));
  }

  Future<void> toggleLanguage() => setLanguage(isArabic ? 'en' : 'ar');
}
