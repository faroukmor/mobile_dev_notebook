import 'package:shared_preferences/shared_preferences.dart';

/// خدمة حفظ تفضيل طريقة عرض الملاحظات (قائمة / شبكة)
class ViewPreferencesService {
  static Future<bool> loadIsGrid() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isGrid') ?? false;
  }

  static Future<void> saveIsGrid(bool isGrid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isGrid', isGrid);
  }
}
