import 'package:flutter/material.dart';

// Global app settings state (saved/loaded by SettingsService).

final localeNotifier = ValueNotifier<Locale>(const Locale('en'));
final themeIdNotifier = ValueNotifier<String>('default');
final followSystemNotifier = ValueNotifier<bool>(true); // switch in Settings
