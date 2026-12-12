import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/models/category.dart';

/// حوار تأكيد حذف فئة. يرجع true عند التأكيد.
class DeleteCategoryDialog {
  static Future<bool?> show(BuildContext context, Category c) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${t(context, 'delete')} "${c.name}"?'),
        content: Text(t(context, 'deleteCategoryNote')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t(context, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t(context, 'delete')),
          ),
        ],
      ),
    );
  }
}
