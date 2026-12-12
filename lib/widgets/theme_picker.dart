import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/services/settings_service.dart';
import 'package:smartnote/core/app_themes.dart';
import 'package:smartnote/widgets/theme_tile.dart';

/// مفتاح "اتباع النظام" + شبكة الثيمات
class ThemePicker extends StatelessWidget {
  final bool followSystem;
  final String selectedThemeId;

  const ThemePicker({
    super.key,
    required this.followSystem,
    required this.selectedThemeId,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ON = follow the phone, OFF = choose a theme below
        Card(
          child: SwitchListTile(
            title: Text(t(context, 'followSystem')),
            value: followSystem,
            onChanged: SettingsService.setFollowSystem,
          ),
        ),
        const SizedBox(height: 16),
        // the themes are greyed out while the switch is ON
        Opacity(
          opacity: followSystem ? 0.4 : 1,
          child: IgnorePointer(
            ignoring: followSystem,
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final theme in kThemes)
                  ThemeTile(
                    theme: theme,
                    label: t(context, theme.id),
                    selected: selectedThemeId == theme.id,
                    onTap: () => SettingsService.setThemeId(theme.id),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
