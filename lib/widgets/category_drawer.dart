import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/models/category.dart';

/// درج جانبي لاختيار فئة الملاحظات
class CategoryDrawer extends StatelessWidget {
  final List<Category> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onCategorySelected;
  final VoidCallback onAddCategory;
  final ValueChanged<Category> onDeleteCategory;

  const CategoryDrawer({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
    required this.onAddCategory,
    required this.onDeleteCategory,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 200,
      child: Container(
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              color: Theme.of(context).colorScheme.primaryContainer,
              alignment: Alignment.centerLeft,
              child: Text(
                t(context, 'categories'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.view_list,
                  color: Theme.of(context).colorScheme.onPrimaryContainer),
              title: Text(t(context, 'all'),
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer)),
              selected: selectedCategoryId == null,
              tileColor: selectedCategoryId == null
                  ? Theme.of(context).colorScheme.primaryContainer.withAlpha(50)
                  : null,
              onTap: () {
                onCategorySelected(null);
                Navigator.pop(context);
              },
            ),
            for (final c in categories)
              ListTile(
                title: Text(c.name,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimaryContainer)),
                selected: selectedCategoryId == c.id,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () {
                    Navigator.pop(context);
                    onDeleteCategory(c);
                  },
                ),
                tileColor: selectedCategoryId == c.id
                    ? Theme.of(context).colorScheme.primaryContainer.withAlpha(50)
                    : null,
                onTap: () {
                  onCategorySelected(c.id);
                  Navigator.pop(context);
                },
              ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.add,
                  color: Theme.of(context).colorScheme.onPrimaryContainer),
              title: Text(t(context, 'newCategory'),
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer)),
              onTap: () {
                Navigator.pop(context);
                onAddCategory();
              },
            ),
          ],
        ),
      ),
    );
  }
}