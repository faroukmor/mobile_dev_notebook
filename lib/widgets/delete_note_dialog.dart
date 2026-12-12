import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';

/// حوار تأكيد حذف ملاحظة. يرجع true عند التأكيد.
class DeleteNoteDialog {
  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t(context, 'deleteNoteQ')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t(context, 'cancel'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(t(context, 'delete'))),
        ],
      ),
    );
  }
}
