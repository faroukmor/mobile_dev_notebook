import 'package:smartnote/database/db.dart';
import 'package:smartnote/models/note.dart';

/// خدمة عمليات الملاحظات (قراءة / حفظ / حذف / مفضلة)
class NoteService {
  static Future<List<Note>> getNotes({
    String search = '',
    int? categoryId,
    bool onlyFavorites = false,
  }) {
    return DB.instance.getNotes(
      search: search,
      categoryId: categoryId,
      onlyFavorites: onlyFavorites,
    );
  }

  static Future<void> save(Note note) => DB.instance.saveNote(note);

  static Future<void> delete(int id) => DB.instance.deleteNote(id);

  static Future<void> toggleFavorite(Note note) =>
      DB.instance.toggleFavorite(note);
}
