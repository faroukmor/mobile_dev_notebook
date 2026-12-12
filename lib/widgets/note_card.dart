import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/models/note.dart';
import 'package:smartnote/services/date_service.dart';

/// بطاقة عرض الملاحظة في القائمة والشبكة
class NoteCard extends StatelessWidget {
  final Note note;
  final String? categoryName;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const NoteCard({
    super.key,
    required this.note,
    required this.categoryName,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final createdAt = DateTime.parse(note.createdAt).toLocal();
    final lang = langOf(context);

    return Card(
      child: ListTile(
        title: Text(
          note.title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 13),
                const SizedBox(width: 4),
                Text(
                  DateService.formatNoteDate(createdAt, lang: lang),
                  style: const TextStyle(fontSize: 11),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.access_time, size: 13),
                const SizedBox(width: 4),
                Text(
                  DateService.formatNoteTime(createdAt),
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                categoryName ?? t(context, 'none'),
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        onTap: onTap,
        trailing: IconButton(
          icon: note.favorite
              ? const Icon(Icons.star, color: Colors.amberAccent)
              : const Icon(Icons.star_border),
          onPressed: onToggleFavorite,
        ),
      ),
    );
  }
}
