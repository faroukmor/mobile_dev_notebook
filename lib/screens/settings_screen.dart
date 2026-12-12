import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/core/app_notifiers.dart';
import 'package:smartnote/widgets/app_background.dart';
import 'package:smartnote/widgets/language_card.dart';
import 'package:smartnote/widgets/theme_picker.dart';

class Settings extends StatelessWidget {
  const Settings({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        appBar: AppBar(title: Text(t(context, 'settings'))),
        body: AnimatedBuilder(
          animation: Listenable.merge(
              [localeNotifier, themeIdNotifier, followSystemNotifier]),
          builder: (context, _) {
            final lang = localeNotifier.value.languageCode;
            final titleStyle = Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ── Language ──
                Text(t(context, 'language'), style: titleStyle),
                const SizedBox(height: 8),
                LanguageCard(lang: lang),
                const SizedBox(height: 28),

                // ── Theme ──
                Text(t(context, 'theme'), style: titleStyle),
                const SizedBox(height: 8),
                ThemePicker(
                  followSystem: followSystemNotifier.value,
                  selectedThemeId: themeIdNotifier.value,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
