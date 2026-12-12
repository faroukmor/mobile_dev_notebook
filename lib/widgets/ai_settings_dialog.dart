import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/services/ai_service.dart';

/// حوار إعداد عنوان خادم الذكاء الاصطناعي.
/// يرجع النص المُدخل عند الحفظ (أو null عند الإلغاء).
class AiSettingsDialog {
  static Future<String?> show(BuildContext context, {required String initialUrl}) {
    final urlController = TextEditingController(text: initialUrl);

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t(context, 'aiConnection')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: urlController,
              decoration: InputDecoration(
                labelText: t(context, 'ollamaAddress'),
                hintText: 'http://192.168.1.5:11434',
              ),
            ),
            const SizedBox(height: 8),
            Text('${t(context, 'modelUsed')}: ${AiService.model}', style: const TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t(context, 'cancel'))),
          TextButton(onPressed: () => Navigator.pop(context, urlController.text), child: Text(t(context, 'save'))),
        ],
      ),
    );
  }
}
