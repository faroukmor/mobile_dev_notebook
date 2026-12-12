import 'package:flutter/material.dart';
import 'package:smartnote/settings.dart';
import 'database/db.dart';
import 'database/init/db_init.dart';
import 'editor_page.dart';
import 'note.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDb();
  await loadSettings();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(
          [localeNotifier, themeIdNotifier, followSystemNotifier]),
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          // language + left/right direction for the whole app
          builder: (context, child) {
            final lang = localeNotifier.value.languageCode;
            return LangScope(
              lang: lang,
              child: Directionality(
                textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                child: child!,
              ),
            );
          },
          theme: buildTheme(activeTheme(false), Brightness.light),
          darkTheme: buildTheme(activeTheme(true), Brightness.dark),
          themeMode: appThemeMode(),
          home: const Home(),
        );
      },
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  List<Note> notes = [];
  List<Category> categories = [];
  String searchText = '';
  int? selectedCategoryId;
  int tab = 0;
  bool isGrid = false;
  String selectedDateFilter = 'all';


  @override
  void initState() {
    super.initState();
    loadCategories();
    loadNotes();
    loadPrefs();
  }

  Future<void> openSettings() async {
    await Navigator.push<Settings>(
      context,
      MaterialPageRoute(builder: (context) => Settings()),
    );
  }
  Future<void> loadPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  setState(() {
    isGrid = prefs.getBool('isGrid') ?? false;
  });
}

  Future<void> toggleGrid() async {
    setState(() {
      isGrid = !isGrid;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isGrid', isGrid);
  }
  
  Future<void> loadCategories() async {
    final result = await DB.instance.getCategories();
    setState(() {
      categories = result;
    });
  }

  Future<void> loadNotes() async {
    final result = await DB.instance.getNotes(
      search: searchText,
      categoryId: selectedCategoryId,
      onlyFavorites: tab == 1,
    );
    final filteredNotes = filterNotesByDate(result);

setState(() {
  notes = filteredNotes;
});
  }
  DateTime subtractMonths(DateTime date, int months) {
  final targetMonth = DateTime(date.year, date.month - months, 1);

  final lastDay = DateUtils.getDaysInMonth(
    targetMonth.year,
    targetMonth.month,
  );

  final day = date.day > lastDay ? lastDay : date.day;

  return DateTime(targetMonth.year, targetMonth.month, day);
}

List<Note> filterNotesByDate(List<Note> allNotes) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final yesterday = today.subtract(const Duration(days: 1));

  final sevenDaysAgo = today.subtract(const Duration(days: 6));
  final thirtyDaysAgo = today.subtract(const Duration(days: 29));

  final threeMonthsAgo = subtractMonths(today, 3);
  final sixMonthsAgo = subtractMonths(today, 6);
  final oneYearAgo = subtractMonths(today, 12);

  return allNotes.where((note) {
    final createdAt = DateTime.parse(note.createdAt).toLocal();

    final noteDate = DateTime(
      createdAt.year,
      createdAt.month,
      createdAt.day,
    );

    switch (selectedDateFilter) {
      case 'today':
        return noteDate.isAtSameMomentAs(today);

      case 'yesterday':
        return noteDate.isAtSameMomentAs(yesterday);

      case '7_days':
        return !noteDate.isBefore(sevenDaysAgo) &&
            !noteDate.isAfter(today);

      case '30_days':
        return !noteDate.isBefore(thirtyDaysAgo) &&
            !noteDate.isAfter(today);

      case '3_months':
        return !noteDate.isBefore(threeMonthsAgo) &&
            !noteDate.isAfter(today);

      case '6_months':
        return !noteDate.isBefore(sixMonthsAgo) &&
            !noteDate.isAfter(today);

      case '1_year':
        return !noteDate.isBefore(oneYearAgo) &&
            !noteDate.isAfter(today);

      case 'older':
        return noteDate.isBefore(oneYearAgo);

      default:
        return true;
    }
  }).toList();
}


  String categoryName(int? id) {
    for (final c in categories) {
      if (c.id == id) return c.name;
    }
    return t(context, 'none');
  }

  Future<void> openEditor([Note? note]) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => EditorPage(note: note)),
    );


    if (result != null) {
      await DB.instance.saveNote(result);
    }
    loadNotes();
  }

String formatNoteDate(DateTime date) {
  final lang =
      context.dependOnInheritedWidgetOfExactType<LangScope>()?.lang ?? 'en';

  final months = lang == 'ar'
      ? [
          'يناير',
          'فبراير',
          'مارس',
          'أبريل',
          'مايو',
          'يونيو',
          'يوليو',
          'أغسطس',
          'سبتمبر',
          'أكتوبر',
          'نوفمبر',
          'ديسمبر'
        ]
      : [
          'January',
          'February',
          'March',
          'April',
          'May',
          'June',
          'July',
          'August',
          'September',
          'October',
          'November',
          'December'
        ];

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatNoteTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');

  return '$hour:$minute';
}

  Widget buildNoteCard(Note note) {
    final createdAt = DateTime.parse(note.createdAt).toLocal();
    return Card(
      child: ListTile(
        title: Text(note.title,
        style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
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
      formatNoteDate(createdAt),
      style: const TextStyle(fontSize: 11),
    ),
    const SizedBox(width: 10),
    const Icon(Icons.access_time, size: 13),
    const SizedBox(width: 4),
    Text(
      formatNoteTime(createdAt),
      style: const TextStyle(fontSize: 11),
    ),
  ],
),

const SizedBox(height: 6),
    Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        categoryName(note.categoryId),
        style: TextStyle(
          fontSize: 11,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
    ),
  ],
),

        onTap: () => openEditor(note),
        trailing: IconButton(
        icon: note.favorite ? Icon(Icons.star ,color: Colors.amberAccent) : Icon(Icons.star_border),
        onPressed: () async {
          await DB.instance.toggleFavorite(note);
          loadNotes();
        },
      ),
      ),
    );
  }

    Future<void> addCategoryDialog() async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t(context, 'newCategory')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: t(context, 'categoryName')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t(context, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(t(context, 'add')),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    final ok = await DB.instance.addCategory(name);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t(context, 'categoryExists'))),
      );
    }
    loadCategories();
  }

  Future<void> deleteCategoryDialog(Category c) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${t(context, 'delete')} "${c.name}"?'),
        content: Text(t(context, 'deleteCategoryNote')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t(context, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t(context, 'delete')),
          ),
        ],
      ),
    );

    if (sure == true) {
      await DB.instance.deleteCategory(c.id);
      if (selectedCategoryId == c.id) selectedCategoryId = null;
      await loadCategories();
      loadNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(child: Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.menu, color: Theme.of(context).colorScheme.onPrimaryContainer),
          onPressed: () => scaffoldKey.currentState!.openDrawer(),
        ),
        title: Text(tab == 0 ? t(context, 'myNotes') : t(context, 'favorites'),
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer)),
        actions: [
      IconButton(
        icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
        onPressed: toggleGrid,
      ),
  IconButton(
        icon: Icon(Icons.settings),
        onPressed: () => openSettings(),
      ),
    SizedBox(width: 10),
    ],
      ),
      drawer: Drawer(
        child: Container(
          width: 160,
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
                  setState(() {
                    selectedCategoryId = null;
                  });
                  loadNotes();
                  Navigator.pop(context);
                },
              ),
              for (final c in categories)
                ListTile(
                  title: Text(c.name,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimaryContainer)),
                  selected: selectedCategoryId == c.id,
                  tileColor: selectedCategoryId == c.id
                      ? Theme.of(context).colorScheme.primaryContainer.withAlpha(50)
                      : null,
                  onTap: () {
                    setState(() {
                      selectedCategoryId = c.id;
                    });
                    loadNotes();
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
                  addCategoryDialog();
                },
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: t(context, 'searchHint'),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                searchText = value.trim();
                loadNotes();
              },
            ),
          ),
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 12),
  child: Row(
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.date_range, size: 18),
          const SizedBox(width: 6),
          Text(
            formatNoteDate(DateTime.now()),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
      const Spacer(),
      SizedBox(
        width: 100,
        child: DropdownButton<String>(
          isDense: true,
          alignment: Alignment.centerRight,
          value: selectedDateFilter,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
          iconSize: 16,
          underline: const SizedBox(),
          items: [
            DropdownMenuItem(
              value: 'all',
              child: Text(t(context, 'allDates'), overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: 'today',
              child: Text(t(context, 'today'), overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: 'yesterday',
              child: Text(t(context, 'yesterday'), overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: '7_days',
              child: Text(t(context, 'last7'), overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: '30_days',
              child: Text(t(context, 'last30'), overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: '3_months',
              child: Text(t(context, 'last3m'), overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: '6_months',
              child: Text(t(context, 'last6m'), overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: '1_year',
              child: Text(t(context, 'lastYear'), overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: 'older',
              child: Text(t(context, 'older'), overflow: TextOverflow.ellipsis),
            ),
          ],

          onChanged: (value) {
            if (value == null) return;

            setState(() {
              selectedDateFilter = value;
            });

            loadNotes();
          },
        ),
      ),
    ],
  ),
),
          Expanded(
            child: notes.isEmpty
                ? Center(child: Text(t(context, 'noNotes')))
                : isGrid
    ? GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.5,
        ),
        itemCount: notes.length,
        itemBuilder: (context, index) => buildNoteCard(notes[index]),
      )
    : ListView.builder(
        itemCount: notes.length,
        itemBuilder: (context, index) => buildNoteCard(notes[index]),
      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openEditor(),
        child: const Icon(Icons.add),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      bottomNavigationBar: NavigationBar(
  selectedIndex: tab,
  onDestinationSelected: (index) {
    setState(() {
      tab = index;
    });
    loadNotes();
  },
  destinations: [
    NavigationDestination(icon: const Icon(Icons.notes), label: t(context, 'notes')),
    NavigationDestination(icon: const Icon(Icons.star, color: Colors.yellowAccent), label: t(context, 'favorites')),
  ],
),
    ));
  }
}