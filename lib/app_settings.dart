import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ───────── 1. The 4 themes ─────────

class AppBg {
  final String id; // also the name key in the translations below
  final Color top;
  final Color bottom;
  final Color seed; // main color of buttons, etc.
  final bool dark;
  final String? image; // picture file in assets/bg (null = plain color)

  const AppBg(this.id, this.top, this.bottom, this.seed,
      {this.dark = false, this.image});
}

const kDefault =
    AppBg('default', Color(0xFFFFFFFF), Color(0xFFF2F2F7), Color(0xFF5C6BC0));
const kDark = AppBg('dark', Color(0xFF1C1C1E), Color(0xFF000000), Color(0xFF7C8CF0),
    dark: true);
// Pictures: files inside the assets/bg folder. To use another one, replace the file.
const kSunset = AppBg('sunset', Color(0xFF2A1B54), Color(0xFFD9735F), Color(0xFFFF8A65),
    dark: true, image: 'assets/bg/sunset.jpg');
const kSky = AppBg('sky', Color(0xFFAAD2FA), Color(0xFFFFECE1), Color(0xFF4A8FE0),
    image: 'assets/bg/sky.jpg');

const List<AppBg> kThemes = [kDefault, kDark, kSunset, kSky];

// ───────── 2. Saved settings ─────────

final localeNotifier = ValueNotifier<Locale>(const Locale('en'));
final themeIdNotifier = ValueNotifier<String>('default');
final followSystemNotifier = ValueNotifier<bool>(true); // switch in Settings

AppBg get selectedTheme =>
    kThemes.firstWhere((b) => b.id == themeIdNotifier.value, orElse: () => kDefault);

/// Switch ON  -> the app follows the phone (white by day, dark by night).
/// Switch OFF -> the app uses the theme you picked.
AppBg activeTheme(bool phoneIsDark) {
  if (followSystemNotifier.value) return phoneIsDark ? kDark : kDefault;
  return selectedTheme;
}

ThemeMode appThemeMode() {
  if (followSystemNotifier.value) return ThemeMode.system;
  return selectedTheme.dark ? ThemeMode.dark : ThemeMode.light;
}

Future<void> loadSettings() async {
  final prefs = await SharedPreferences.getInstance();
  localeNotifier.value = Locale(prefs.getString('lang') ?? 'en');
  themeIdNotifier.value = prefs.getString('themeId') ?? 'default';
  followSystemNotifier.value = prefs.getBool('followSystem') ?? true;
}

Future<void> setLocale(String code) async {
  localeNotifier.value = Locale(code);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('lang', code);
}

Future<void> setThemeId(String id) async {
  themeIdNotifier.value = id;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('themeId', id);
}

Future<void> setFollowSystem(bool value) async {
  followSystemNotifier.value = value;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('followSystem', value);
}

// ───────── 3. Translations (add more words here) ─────────

const _words = {
  'en': {
    'settings': 'Settings',
    'language': 'Language',
    'theme': 'Theme',
    'default': 'Light',
    'dark': 'Dark',
    'sunset': 'Sunset',
    'sky': 'Sky',
    'myNotes': 'My Notes',
    'favorites': 'Favorites',
    'notes': 'Notes',
    'searchHint': 'Search by title',
    'noNotes': 'No notes',
    'followSystem': 'Follow system mode',
    'newCategory': 'New category',
    'categoryName': 'Category name',
    'cancel': 'Cancel',
    'add': 'Add',
    'categoryExists': 'This category already exists',
    'delete': 'Delete',
    'deleteCategoryNote': 'Notes in this category will be kept, without a category.',
    'date': 'Date:',
    'allDates': 'All dates',
    'today': 'Today',
    'yesterday': 'Yesterday',
    'last7': 'Last 7 days',
    'last30': 'Last 30 days',
    'last3m': 'Last 3 months',
    'last6m': 'Last 6 months',
    'lastYear': 'Last year',
    'older': 'Older',
    'newLabel': 'New',
    'all': 'All',
    'none': 'None',
    'writeFirst': 'Write some text first',
    'aiUnavailable': 'AI unavailable (is the PC on? same Wi-Fi?)',
    'aiConnection': 'AI connection',
    'ollamaAddress': 'Ollama server address',
    'modelUsed': 'Model used',
    'save': 'Save',
    'quoteError': 'Could not get a quote',
    'required': 'Title and content are required',
    'deleteNoteQ': 'Delete this note?',
    'newNote': 'New note',
    'editNote': 'Edit note',
    'title': 'Title',
    'category': 'Category',
    'content': 'Content',
    'quote': 'Quote',
  },
  'ar': {
    'settings': 'الإعدادات',
    'language': 'اللغة',
    'theme': 'المظهر',
    'default': 'فاتح',
    'dark': 'داكن',
    'sunset': 'غروب',
    'sky': 'سماء',
    'myNotes': 'ملاحظاتي',
    'favorites': 'المفضلة',
    'notes': 'الملاحظات',
    'searchHint': 'ابحث بالعنوان',
    'noNotes': 'لا توجد ملاحظات',
    'followSystem': 'اتباع وضع النظام',
    'newCategory': 'فئة جديدة',
    'categoryName': 'اسم الفئة',
    'cancel': 'إلغاء',
    'add': 'إضافة',
    'categoryExists': 'هذه الفئة موجودة بالفعل',
    'delete': 'حذف',
    'deleteCategoryNote': 'ستبقى ملاحظات هذه الفئة بدون فئة.',
    'date': 'التاريخ:',
    'allDates': 'كل التواريخ',
    'today': 'اليوم',
    'yesterday': 'أمس',
    'last7': 'آخر 7 أيام',
    'last30': 'آخر 30 يومًا',
    'last3m': 'آخر 3 أشهر',
    'last6m': 'آخر 6 أشهر',
    'lastYear': 'السنة الماضية',
    'older': 'الأقدم',
    'newLabel': 'جديدة',
    'all': 'الكل',
    'none': 'بدون',
    'writeFirst': 'اكتب نصًا أولًا',
    'aiUnavailable': 'الذكاء الاصطناعي غير متاح (هل الكمبيوتر يعمل؟ نفس الواي فاي؟)',
    'aiConnection': 'اتصال الذكاء الاصطناعي',
    'ollamaAddress': 'عنوان خادم Ollama',
    'modelUsed': 'النموذج المستخدم',
    'save': 'حفظ',
    'quoteError': 'تعذر جلب اقتباس',
    'required': 'العنوان والمحتوى مطلوبان',
    'deleteNoteQ': 'حذف هذه الملاحظة؟',
    'newNote': 'ملاحظة جديدة',
    'editNote': 'تعديل الملاحظة',
    'title': 'العنوان',
    'category': 'الفئة',
    'content': 'المحتوى',
    'quote': 'اقتباس',
  },
};

/// Tells every page which language is active, so they refresh when it changes.
/// (main.dart puts it around the whole app.)
class LangScope extends InheritedWidget {
  final String lang;
  const LangScope({super.key, required this.lang, required super.child});

  @override
  bool updateShouldNotify(LangScope old) => old.lang != lang;
}

/// Usage: t(context, 'settings')
String t(BuildContext context, String key) {
  final lang =
      context.dependOnInheritedWidgetOfExactType<LangScope>()?.lang ?? 'en';
  return _words[lang]?[key] ?? _words['en']![key] ?? key;
}

// ───────── 4. Look of the app ─────────

// Font of the whole app. Keep null for the phone's normal font.
// If you added the SF Pro font in pubspec.yaml, write: 'SFPro'
const String? kAppFont = null;

ThemeData buildTheme(AppBg bg, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final glass = isDark ? Colors.white.withAlpha(24) : Colors.white.withAlpha(175);
  final scheme = ColorScheme.fromSeed(seedColor: bg.seed, brightness: brightness)
      .copyWith(surfaceContainerLow: glass); // cards

  return ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: kAppFont).copyWith(
    scaffoldBackgroundColor: Colors.transparent, // so the background shows
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: glass),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: glass,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    // iPhone-style page slide
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}

// ───────── 5. Background ─────────

/// Wrap every page like this: AppBackground(child: Scaffold(...))
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([themeIdNotifier, followSystemNotifier]),
      builder: (context, _) {
        final phoneIsDark = Theme.of(context).brightness == Brightness.dark;
        return Stack(
          fit: StackFit.expand,
          children: [ThemePaint(activeTheme(phoneIsDark)), child],
        );
      },
    );
  }
}

/// Paints a theme: a color gradient, and the picture on top if it has one.
/// (If the picture file is missing, the gradient stays.)
class ThemePaint extends StatelessWidget {
  final AppBg bg;
  const ThemePaint(this.bg, {super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [bg.top, bg.bottom],
            ),
          ),
        ),
        if (bg.image != null)
          Image.asset(
            bg.image!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => const SizedBox(),
          ),
      ],
    );
  }
}
