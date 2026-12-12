import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:smartnote/core/app_themes.dart';

// ───────── Look of the app ─────────

// Font of the whole app. Keep null for the phone's normal font.
// If you added the SF Pro font in pubspec.yaml, write: 'SFPro'
const String? kAppFont = null;

ThemeData buildTheme(AppBg bg, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final glass = isDark ? Colors.white.withAlpha(24) : Colors.white.withAlpha(175);
  final scheme = ColorScheme.fromSeed(seedColor: bg.seed, brightness: brightness)
      .copyWith(surfaceContainerLow: glass); // cards

  return ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: kAppFont).copyWith(
    scaffoldBackgroundColor: Colors.transparent, // so the background shows
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: glass),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: glass,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    // iPhone-style page slide
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}
