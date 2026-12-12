import 'package:flutter/material.dart';
import 'app_settings.dart';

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
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('English'),
                        trailing: lang == 'en' ? const Icon(Icons.check) : null,
                        onTap: () => setLocale('en'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        title: const Text('العربية'),
                        trailing: lang == 'ar' ? const Icon(Icons.check) : null,
                        onTap: () => setLocale('ar'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // ── Theme ──
                Text(t(context, 'theme'), style: titleStyle),
                const SizedBox(height: 8),
                // ON = follow the phone, OFF = choose a theme below
                Card(
                  child: SwitchListTile(
                    title: Text(t(context, 'followSystem')),
                    value: followSystemNotifier.value,
                    onChanged: setFollowSystem,
                  ),
                ),
                const SizedBox(height: 16),
                // the themes are greyed out while the switch is ON
                Opacity(
                  opacity: followSystemNotifier.value ? 0.4 : 1,
                  child: IgnorePointer(
                    ignoring: followSystemNotifier.value,
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final theme in kThemes)
                          _ThemeTile(
                            theme: theme,
                            label: t(context, theme.id),
                            selected: themeIdNotifier.value == theme.id,
                            onTap: () => setThemeId(theme.id),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A small preview square with the theme name under it.
class _ThemeTile extends StatelessWidget {
  final AppBg theme;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.theme,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 80,
            height: 110,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? primary : Colors.grey.withAlpha(100),
                width: selected ? 3 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ThemePaint(theme),
                  if (selected)
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: primary,
                          child: const Icon(Icons.check, size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(label),
        ],
      ),
    );
  }
}
