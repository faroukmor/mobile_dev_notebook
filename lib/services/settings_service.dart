import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartnote/core/app_notifiers.dart';

/// خدمة حفظ وتحميل إعدادات التطبيق (اللغة، المظهر، اتباع النظام)
class SettingsService {
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    localeNotifier.value = Locale(prefs.getString('lang') ?? 'en');
    themeIdNotifier.value = prefs.getString('themeId') ?? 'default';
    followSystemNotifier.value = prefs.getBool('followSystem') ?? true;
  }

  static Future<void> setLocale(String code) async {
    localeNotifier.value = Locale(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', code);
  }

  static Future<void> setThemeId(String id) async {
    themeIdNotifier.value = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeId', id);
  }

  static Future<void> setFollowSystem(bool value) async {
    followSystemNotifier.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('followSystem', value);
  }
}
