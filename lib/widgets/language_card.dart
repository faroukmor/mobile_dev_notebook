import 'package:flutter/material.dart';
import 'package:smartnote/services/settings_service.dart';

/// بطاقة اختيار اللغة
class LanguageCard extends StatelessWidget {
  final String lang;

  const LanguageCard({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            title: const Text('English'),
            trailing: lang == 'en' ? const Icon(Icons.check) : null,
            onTap: () => SettingsService.setLocale('en'),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('العربية'),
            trailing: lang == 'ar' ? const Icon(Icons.check) : null,
            onTap: () => SettingsService.setLocale('ar'),
          ),
        ],
      ),
    );
  }
}
