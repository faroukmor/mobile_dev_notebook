import 'package:flutter/material.dart';
import 'package:smartnote/core/app_notifiers.dart';
import 'package:smartnote/core/app_themes.dart';
import 'package:smartnote/core/theme_selector.dart';

// ───────── Background ─────────

/// Wrap every page like this: AppBackground(child: Scaffold(...))
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([themeIdNotifier, followSystemNotifier]),
      builder: (context, _) {
        final phoneIsDark = Theme.of(context).brightness == Brightness.dark;
        return Stack(
          fit: StackFit.expand,
          children: [ThemePaint(activeTheme(phoneIsDark)), child],
        );
      },
    );
  }
}

/// Paints a theme: a color gradient, and the picture on top if it has one.
/// (If the picture file is missing, the gradient stays.)
class ThemePaint extends StatelessWidget {
  final AppBg bg;
  const ThemePaint(this.bg, {super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [bg.top, bg.bottom],
            ),
          ),
        ),
        if (bg.image != null)
          Image.asset(
            bg.image!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => const SizedBox(),
          ),
      ],
    );
  }
}
