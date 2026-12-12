import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';

/// حقل البحث بالعنوان
class NoteSearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const NoteSearchField({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: t(context, 'searchHint'),
          border: const OutlineInputBorder(),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
