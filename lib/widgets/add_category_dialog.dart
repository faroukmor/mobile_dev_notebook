import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';

/// حوار إضافة فئة جديدة. يرجع اسم الفئة (أو null عند الإلغاء).
class AddCategoryDialog {
  static Future<String?> show(BuildContext context) {
    final controller = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t(context, 'newCategory')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: t(context, 'categoryName')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t(context, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(t(context, 'add')),
          ),
        ],
      ),
    );
  }
}
