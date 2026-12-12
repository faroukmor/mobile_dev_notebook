import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/models/category.dart';
import 'package:smartnote/models/note.dart';
import 'package:smartnote/widgets/note_card.dart';

/// عرض الملاحظات: قائمة أو شبكة (أو رسالة "لا توجد ملاحظات")
class NotesView extends StatelessWidget {
  final List<Note> notes;
  final List<Category> categories;
  final bool isGrid;
  final ValueChanged<Note> onOpen;
  final ValueChanged<Note> onToggleFavorite;

  const NotesView({
    super.key,
    required this.notes,
    required this.categories,
    required this.isGrid,
    required this.onOpen,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return Center(child: Text(t(context, 'noNotes')));
    }

    String? categoryNameOf(int? id) {
      for (final c in categories) {
        if (c.id == id) return c.name;
      }
      return null;
    }

    Widget buildCard(BuildContext context, int index) => NoteCard(
          note: notes[index],
          categoryName: categoryNameOf(notes[index].categoryId),
          onTap: () => onOpen(notes[index]),
          onToggleFavorite: () => onToggleFavorite(notes[index]),
        );

    return isGrid
        ? GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.5,
            ),
            itemCount: notes.length,
            itemBuilder: buildCard,
          )
        : ListView.builder(
            itemCount: notes.length,
            itemBuilder: buildCard,
          );
  }
}
