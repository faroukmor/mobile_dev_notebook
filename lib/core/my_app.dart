import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/screens/home_screen.dart';
import 'package:smartnote/core/app_notifiers.dart';
import 'package:smartnote/core/theme_builder.dart';
import 'package:smartnote/core/theme_selector.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(
          [localeNotifier, themeIdNotifier, followSystemNotifier]),
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          // language + left/right direction for the whole app
          builder: (context, child) {
            final lang = localeNotifier.value.languageCode;
            return LangScope(
              lang: lang,
              child: Directionality(
                textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                child: child!,
              ),
            );
          },
          theme: buildTheme(activeTheme(false), Brightness.light),
          darkTheme: buildTheme(activeTheme(true), Brightness.dark),
          themeMode: appThemeMode(),
          home: const Home(),
        );
      },
    );
  }
}
