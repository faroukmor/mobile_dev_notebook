import 'package:flutter/material.dart';
import 'package:smartnote/core/app_notifiers.dart';
import 'package:smartnote/core/app_themes.dart';

AppBg get selectedTheme =>
    kThemes.firstWhere((b) => b.id == themeIdNotifier.value, orElse: () => kDefault);

/// Switch ON  -> the app follows the phone (white by day, dark by night).
/// Switch OFF -> the app uses the theme you picked.
AppBg activeTheme(bool phoneIsDark) {
  if (followSystemNotifier.value) return phoneIsDark ? kDark : kDefault;
  return selectedTheme;
}

ThemeMode appThemeMode() {
  if (followSystemNotifier.value) return ThemeMode.system;
  return selectedTheme.dark ? ThemeMode.dark : ThemeMode.light;
}
