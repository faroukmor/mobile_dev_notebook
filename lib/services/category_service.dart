import 'package:smartnote/database/db.dart';
import 'package:smartnote/models/category.dart';

/// خدمة عمليات الفئات (قراءة / إضافة / حذف)
class CategoryService {
  static Future<List<Category>> getAll() => DB.instance.getCategories();

  /// Returns false if the name already exists.
  static Future<bool> add(String name) => DB.instance.addCategory(name);

  static Future<void> delete(int id) => DB.instance.deleteCategory(id);
}
