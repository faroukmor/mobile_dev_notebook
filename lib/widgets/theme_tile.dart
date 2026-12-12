import 'package:flutter/material.dart';
import 'package:smartnote/core/app_themes.dart';
import 'package:smartnote/widgets/app_background.dart';

/// A small preview square with the theme name under it.
class ThemeTile extends StatelessWidget {
  final AppBg theme;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const ThemeTile({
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
