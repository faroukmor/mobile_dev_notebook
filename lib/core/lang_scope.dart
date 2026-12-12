import 'package:flutter/material.dart';
import 'package:smartnote/core/translations.dart';

/// Tells every page which language is active, so they refresh when it changes.
/// (main.dart puts it around the whole app.)
class LangScope extends InheritedWidget {
  final String lang;
  const LangScope({super.key, required this.lang, required super.child});

  @override
  bool updateShouldNotify(LangScope old) => old.lang != lang;
}

/// Usage: t(context, 'settings')
String t(BuildContext context, String key) {
  final lang =
      context.dependOnInheritedWidgetOfExactType<LangScope>()?.lang ?? 'en';
  return kTranslations[lang]?[key] ?? kTranslations['en']![key] ?? key;
}

/// Current language code (same lookup that `t()` uses).
String langOf(BuildContext context) {
  return context.dependOnInheritedWidgetOfExactType<LangScope>()?.lang ?? 'en';
}
