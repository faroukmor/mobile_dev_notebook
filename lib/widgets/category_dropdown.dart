import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/models/category.dart';

/// قائمة اختيار فئة الملاحظة
class CategoryDropdown extends StatelessWidget {
  final List<Category> categories;
  final int? categoryId;
  final ValueChanged<int?> onChanged;

  const CategoryDropdown({
    super.key,
    required this.categories,
    required this.categoryId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int?>(
      // ignore: deprecated_member_use
      value: categories.any((c) => c.id == categoryId) ? categoryId : null,
      decoration: InputDecoration(
        labelText: t(context, 'category'),
        border: OutlineInputBorder(),
      ),
      items: [
        DropdownMenuItem<int?>(value: null, child: Text(t(context, 'none'))),
        ...categories.map((category) {
          return DropdownMenuItem<int?>(
            value: category.id,
            child: Text(category.name),
          );
        }),
      ],
      onChanged: onChanged,
    );
  }
}
