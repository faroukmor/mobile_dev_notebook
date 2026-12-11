import 'package:flutter/material.dart';
import 'package:smartnote/settings.dart';
import 'database/db.dart';
import 'database/init/db_init.dart';
import 'editor_page.dart';
import 'note.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDb();
  await loadTheme();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.light,
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.dark,
            useMaterial3: true,
          ),
          themeMode: mode,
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
    final result = await Navigator.push<Settings>(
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
    return 'Aucune';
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
  const months = [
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

  return '${months[date.month - 1]} ${date.day}, ${date.year}';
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
        title: const Text('Nouvelle catégorie'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nom de la catégorie'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    final ok = await DB.instance.addCategory(name);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cette catégorie existe déjà')),
      );
    }
    loadCategories();
  }

  Future<void> deleteCategoryDialog(Category c) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer "${c.name}" ?'),
        content: const Text('Les notes de cette catégorie resteront, sans catégorie.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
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
    return Scaffold(
      appBar: AppBar(title: Text(tab == 0 ? 'Mes notes' : 'Favoris'),
      actions: [
      IconButton(
        icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
        onPressed: toggleGrid,
      ),
      PopupMenuButton<ThemeMode>(
  icon: const Icon(Icons.brightness_6),
  tooltip: 'Theme',
  onSelected: setTheme,
  itemBuilder: (context) => const [
    PopupMenuItem(value: ThemeMode.system, child: Text('system')),
    PopupMenuItem(value: ThemeMode.light, child: Text('light')),
    PopupMenuItem(value: ThemeMode.dark, child: Text('dark')),
  ],
),
  IconButton(
        icon: Icon(Icons.settings),
        onPressed: () => openSettings(),
      ),
    SizedBox(width: 10),
    ],),
      
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Rechercher par titre',
                border: OutlineInputBorder(),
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
      const Icon(Icons.date_range),
      const SizedBox(width: 8),
      const Text('Date:'),
      const Spacer(),

      DropdownButton<String>(
        value: selectedDateFilter,

        items: const [
          DropdownMenuItem(
            value: 'all',
            child: Text('Toutes les dates'),
          ),
          DropdownMenuItem(
            value: 'today',
            child: Text("Aujourd'hui"),
          ),
          DropdownMenuItem(
            value: 'yesterday',
            child: Text('Hier'),
          ),
          DropdownMenuItem(
            value: '7_days',
            child: Text('7 derniers jours'),
          ),
          DropdownMenuItem(
            value: '30_days',
            child: Text('30 derniers jours'),
          ),
          DropdownMenuItem(
            value: '3_months',
            child: Text('3 derniers mois'),
          ),
          DropdownMenuItem(
            value: '6_months',
            child: Text('6 derniers mois'),
          ),
          DropdownMenuItem(
            value: '1_year',
            child: Text('Dernière année'),
          ),
          DropdownMenuItem(
            value: 'older',
            child: Text('Plus anciennes'),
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
    ],
  ),
),
             SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ActionChip(
                    backgroundColor:
                    Theme.of(context).colorScheme.primaryContainer,

                    avatar: const Icon(Icons.add, size: 18),
                    label: const Text('Nouvelle'),
                    onPressed: addCategoryDialog,
                  ),
                ),
                Padding(                  
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    
                    label: const Text('Toutes'),
                    selected: selectedCategoryId == null,
                    backgroundColor:
                    Theme.of(context).colorScheme.primaryContainer,

                    selectedColor:
                    Theme.of(context).colorScheme.primaryContainer,

                    onSelected: (_) {
                      selectedCategoryId = null;
                      loadNotes();
                    },
                  ),
                ),
                  for (final c in categories)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onLongPress: () => deleteCategoryDialog(c),
                      child: ChoiceChip(
                        label: Text(c.name),
                        selected: selectedCategoryId == c.id,
                        backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,

                        selectedColor:
                        Theme.of(context).colorScheme.primaryContainer,
                        onSelected: (_) {
                          selectedCategoryId = c.id;
                          loadNotes();
                        },
                      ),
                    ),
                  ),
                SizedBox(width: 16),
              ],
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? const Center(child: Text('Aucune note'))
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
        backgroundColor: const Color.fromARGB(255, 83, 34, 168),
      ),
      bottomNavigationBar: NavigationBar(
  selectedIndex: tab,
  onDestinationSelected: (index) {
    setState(() {
      tab = index;
    });
    loadNotes();
  },
  destinations: const [
    NavigationDestination(icon: Icon(Icons.notes), label: 'Notes'),
    NavigationDestination(icon: Icon(Icons.star, color: Colors.yellowAccent), label: 'Favoris'),
  ],
),
    );
  }
}